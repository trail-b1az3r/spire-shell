# spire-update --warning: silencing the update notices
spire-update --warning
spire-update --warning shut_up
echo "status $status"
spire-update --warning Shut_Up
echo "status $status"
spire-update --warning SHUT_UP
echo "status $status"
echo "var: $spire_update_warning"
grep spire_update_warning ~/.local/share/spire/universal_variables
spire-update --warning
spire-update --warning=ON
echo "status $status"
set -q spire_update_warning; or echo "var gone"
grep -c spire_update_warning ~/.local/share/spire/universal_variables
spire-update --warning
spire-update --warning=SHUT_UP
spire-update --warning on
