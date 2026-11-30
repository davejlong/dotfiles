CONFIGDIR="$HOME/.config/nvim"
CONFIGFILE="$CONFIGDIR/init.lua"
AUTOLOADDIR="$CONFIGDIR/autoload"
PLUGFILE="$AUTOLOADDIR/plug.vim"
PLUGURI="https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim"

pushd $(dirname $0)

if [ ! -d "$CONFIGDIR" ]; then mkdir $CONFIGDIR; fi
if [ ! -d "$AUTOLOADDIR" ]; then mkdir $AUTOLOADDIR; fi

ln --symbolic "$(pwd)/init.lua" $CONFIGFILE

wget --output-document="$PLUGFILE" $PLUGURI

nvim --headless -c 'PlugInstall' -c 'q' -c 'q'

popd
