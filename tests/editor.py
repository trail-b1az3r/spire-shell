#!/usr/bin/env python3
"""Drives the interactive line editor in a pseudo-terminal and checks what the
screen shows. tests/run.sh runs it when python3 is there (standard library
only). tests/editor.py NAME runs one check."""
import fcntl
import os
import pty
import re
import select
import shutil
import signal
import struct
import sys
import tempfile
import termios
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HISTORY = ["echo first-entry", "git status", "ls -la /tmp", "echo last-entry"]


class Screen:
    """The part of a VT100 the editor uses, with its delayed line wrap."""

    def __init__(self, cols, rows):
        self.cols, self.rows = cols, rows
        self.cells = [[" "] * cols for _ in range(rows)]
        self.x = self.y = 0
        self.wrap = False
        self.rest = ""

    def newline(self):
        if self.y == self.rows - 1:
            self.cells.pop(0)
            self.cells.append([" "] * self.cols)
        else:
            self.y += 1

    def csi(self, args, op):
        if args.startswith("?") or op in "mt":
            return
        nums = [int(a) if a else 0 for a in args.split(";")]
        n = max(1, nums[0])
        self.wrap = False
        if op == "A":
            self.y = max(0, self.y - n)
        elif op == "B":
            self.y = min(self.rows - 1, self.y + n)
        elif op == "C":
            self.x = min(self.cols - 1, self.x + n)
        elif op == "D":
            self.x = max(0, self.x - n)
        elif op == "G":
            self.x = min(self.cols, n) - 1
        elif op == "H":
            self.y = n - 1
            self.x = max(1, nums[1] if len(nums) > 1 else 1) - 1
        elif op in "JK":
            row = self.cells[self.y]
            if nums[0] == 2:
                self.cells = [[" "] * self.cols for _ in range(self.rows)]
                return
            row[self.x:] = [" "] * (self.cols - self.x)
            if op == "J":
                for y in range(self.y + 1, self.rows):
                    self.cells[y] = [" "] * self.cols

    def feed(self, text):
        text = self.rest + text
        self.rest = ""
        i = 0
        while i < len(text):
            c = text[i]
            if c == "\x1b":
                m = re.compile(r"\x1b(?:\[([0-9;?]*)([@-~])|\][^\x07\x1b]*(?:\x07|\x1b\\)|[()].|[^\[\]()])").match(text, i)
                if not m:
                    self.rest = text[i:]
                    return
                if m.group(2):
                    self.csi(m.group(1), m.group(2))
                i = m.end()
                continue
            i += 1
            if c == "\r":
                self.x, self.wrap = 0, False
            elif c == "\n":
                self.wrap = False
                self.newline()
            elif c == "\b":
                self.x, self.wrap = max(0, self.x - 1), False
            elif c >= " ":
                if self.wrap:
                    self.x, self.wrap = 0, False
                    self.newline()
                self.cells[self.y][self.x] = c
                if self.x == self.cols - 1:
                    self.wrap = True
                else:
                    self.x += 1

    def text(self):
        return "\n".join("".join(r).rstrip() for r in self.cells).rstrip()


class Session:
    def __init__(self, cols=40, rows=24, config="", history=HISTORY, env=None):
        self.home = tempfile.mkdtemp()
        self.work = os.path.join(self.home, "work")
        os.makedirs(self.work)
        os.makedirs(self.home + "/.local/share/spire")
        os.makedirs(self.home + "/.config/fish")
        with open(self.home + "/.local/share/spire/history", "w") as f:
            f.write("".join(h + "\n" for h in history))
        if "function fish_prompt" not in config:
            config += "\nfunction fish_prompt; printf '> '; end\n"
        with open(self.home + "/.config/fish/config.fish", "w") as f:
            f.write("set -g spire_animate no\n" + config)
        self.screen = Screen(cols, rows)
        self.pid, self.fd = pty.fork()
        if self.pid == 0:
            for k in list(os.environ):
                if k.startswith("XDG_"):
                    del os.environ[k]
            os.environ.update(HOME=self.home, TERM="xterm-256color", spire_update_warning="SHUT_UP",
                              **(env or {}))
            os.chdir(self.work)
            os.execv("/bin/sh", ["sh", ROOT + "/spire"])
        self.size(cols, rows)
        self.wait(lambda s: s.endswith(">") or "> " in s, 30)
        self.settle()

    def size(self, cols, rows):
        fcntl.ioctl(self.fd, termios.TIOCSWINSZ, struct.pack("HHHH", rows, cols, 0, 0))

    def pump(self, seconds):
        if select.select([self.fd], [], [], seconds)[0]:
            try:
                data = os.read(self.fd, 65536)
            except OSError:
                return False
            self.screen.feed(data.decode("utf-8", "replace"))
            return True
        return False

    def settle(self, quiet=0.6):
        while self.pump(quiet):
            pass

    def wait(self, test, seconds=8):
        end = time.time() + seconds
        while time.time() < end:
            if test(self.screen.text()):
                return True
            self.pump(0.1)
        return test(self.screen.text())

    def send(self, *parts, gap=0.0):
        for p in parts:
            os.write(self.fd, p.encode())
            if gap:
                time.sleep(gap)
        self.settle()

    def close(self):
        try:
            os.kill(self.pid, signal.SIGKILL)
        except OSError:
            pass
        os.close(self.fd)
        os.waitpid(self.pid, 0)
        shutil.rmtree(self.home, ignore_errors=True)


UP, DOWN, RIGHT, LEFT, CTRL_A, CTRL_U = "\x1b[A", "\x1b[B", "\x1b[C", "\x1b[D", "\x01", "\x15"
LONG = "echo " + "abcdefghi " * 9


def kept(s, what="KEEPME"):
    got = [l for l in s.screen.text().split("\n") if l.startswith(what)]
    assert len(got) == 3, "earlier output was erased:\n" + s.screen.text()


def with_output(**kw):
    s = Session(**kw)
    s.send("printf 'KEEPME%s\\n' 1 2 3\r")
    kept(s)
    return s


def last(s):
    return s.screen.text().split("\n")[-1]


def check_move_in_wrapped_line():
    s = with_output()
    s.send(LONG)
    s.send(CTRL_A)
    for _ in range(6):
        s.send(RIGHT)
    kept(s)
    s.send("X")
    kept(s)
    assert "> echo aXbc" in s.screen.text(), s.screen.text()
    return s


def check_history_from_wrapped_line():
    s = with_output(history=HISTORY + [LONG + "one", LONG + "two"])
    for k in (UP, CTRL_A, LEFT, UP, UP, DOWN, DOWN):
        s.send(k)
        kept(s)
    return s


def check_exact_width():
    s = with_output()
    s.send("echo " + "x" * 33)  # with the prompt: exactly 40 columns
    for k in (LEFT, LEFT, RIGHT, RIGHT, "y", "\x7f", "\x7f"):
        s.send(k)
        kept(s)
    assert s.screen.text().count("echo x") == 1, s.screen.text()
    return s


def check_prompt_escapes():
    # a window title (OSC) and the charset reset tput sgr0 sends take no columns
    s = with_output(config="function fish_prompt; printf '\\e]0;a very long window title for this terminal here\\a> \\e(B\\e[m'; end")
    for k in ("e", "c", "h", "o"):
        s.send(k)
    kept(s)
    assert "> echo" in s.screen.text(), s.screen.text()
    return s


def check_wider_window():
    s = with_output()
    s.send(LONG)
    # the terminal rewraps the line, as xterm-like ones do, then the size changes
    old = s.screen
    s.screen = Screen(100, 24)
    s.screen.feed("KEEPME1\r\nKEEPME2\r\nKEEPME3\r\n> " + LONG)
    del old
    s.size(100, 24)
    s.send("Z")
    kept(s)
    return s


def check_application_arrows():
    # vim and less leave arrows as ESC O A when a dropped connection kills them
    s = Session()
    s.send("\x1bOA")
    assert last(s) == "> echo last-entry", s.screen.text()
    s.send("\x1bOA")
    assert last(s) == "> ls -la /tmp", s.screen.text()
    s.send("\x1bOB")
    assert last(s) == "> echo last-entry", s.screen.text()
    return s


def check_split_arrows():
    # a slow connection delivers one key's bytes in pieces
    s = Session()
    s.send("\x1b", "[A", gap=0.15)
    assert last(s) == "> echo last-entry", s.screen.text()
    s.send("\x1b[", "A", gap=0.15)
    assert last(s) == "> ls -la /tmp", s.screen.text()
    s.send("\x1bO", "A", gap=0.15)
    assert last(s) == "> git status", s.screen.text()
    s.send("\x1b", "[", "B", gap=0.15)
    assert last(s) == "> ls -la /tmp", s.screen.text()
    return s


def check_up_after_edit():
    # editing a recalled line starts a new search from what is typed now
    s = Session()
    s.send("ls")
    s.send(UP)
    assert last(s) == "> ls -la /tmp", s.screen.text()
    s.send(CTRL_U)
    s.send("git")
    s.send(UP)
    s.send(" Z")  # the suggestion looks the same until something is typed
    assert last(s) == "> git status Z", s.screen.text()
    return s


def check_paste_split_end():
    # the marker that ends a paste arrives in pieces; the keys still work after it
    s = Session()
    s.send("\x1b[200~git", "\x1b[20", "1~", gap=0.15)
    s.send(UP)
    s.send(" Z")
    assert last(s) == "> git status Z", s.screen.text()
    return s


def check_down_keeps_line():
    s = Session()
    s.send("typed-text")
    s.send(DOWN)
    assert last(s) == "> typed-text", s.screen.text()
    return s


def check_suggest_command():
    s = Session(history=[])
    s.send("whoa")
    assert last(s) == "> whoami", s.screen.text()
    s.send(RIGHT)
    s.send(" x")
    assert last(s) == "> whoami x", s.screen.text()
    return s


def check_suggest_not_run():
    # Enter runs what was typed, never the grey text
    s = Session(history=[])
    s.send("whoa\r")
    assert "command not found: whoa" in s.screen.text(), s.screen.text()
    return s


def check_suggest_file():
    s = Session(history=[])
    with open(s.work + "/some file.txt", "w") as f:
        f.write("contents-here\n")
    s.send("cat som")
    assert last(s) == "> cat some\\ file.txt", s.screen.text()
    s.send(RIGHT + "\r")
    assert "contents-here" in s.screen.text(), s.screen.text()
    return s


def check_suggest_subcommand():
    s = Session(history=[])
    s.send("git chec")
    assert last(s).startswith("> git check"), s.screen.text()
    return s


def check_history_wins():
    s = Session(history=["whoami --version"])
    s.send("whoa")
    assert last(s) == "> whoami --version", s.screen.text()
    return s


def check_suggest_off():
    s = Session(history=[], config="set -g fish_autosuggestion_enabled 0")
    s.send("whoa")
    assert last(s) == "> whoa", s.screen.text()
    return s


def main():
    names = sys.argv[1:] or [n[6:] for n in globals() if n.startswith("check_")]
    failed = 0
    for n in names:
        try:
            globals()["check_" + n]().close()
            print("PASS: editor " + n)
        except AssertionError as e:
            failed += 1
            print("FAIL: editor %s\n%s" % (n, e))
    return 1 if failed else 0


sys.exit(main())
