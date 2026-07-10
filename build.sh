#!/bin/sh
# This script creates a bundled app of svg2vectordrawable that can be run
# on the command-line using Node.js.
#
#  ./build.sh        Clone svg2vectordrawable repo, install dependencies,
#                    create svg2vd.js bundle, then delete svg2vectordrawable.
#
#  ./bulid.sh dev    Setup a 'development' version of svg2vectordrawable
#                    (also copies this file to ./svg2vectordrawable). Does
#                    NOT delete svg2vectordrawable.

set -e

APP_JS='svg-to-vd.js'
WEBPACK_JS='webpack.svg-to-vd.config.js'
GIT_DIR_NAME='svg2vectordrawable'


# Clone repository. (https://github.com/Ashung/svg2vectordrawable)
if [ ! -d ./$GIT_DIR_NAME ]; then
    git clone https://github.com/Ashung/$GIT_DIR_NAME
fi


# Copy source files.
cp ./src/$APP_JS      $GIT_DIR_NAME
cp ./src/$WEBPACK_JS  $GIT_DIR_NAME


# Install dependencies.
cd $GIT_DIR_NAME
    npm install

    if [ "$1" != "dev" ]; then
        # Build bundle.
        npx webpack --config $WEBPACK_JS --mode production
    fi

cd ..


if [ "$1" = "dev" ]; then
    echo "###########################"
    echo "# $GIT_DIR_NAME has been created for development."
    echo "#"
    echo "#    cd ./$GIT_DIR_NAME"
    echo "#    node $APP_JS                        (dev run)"
    echo "#    npx webpack --config $WEBPACK_JS    (dev build)"
    echo "#"
    echo "# Changes to ./$GIT_DIR_NAME/$APP_JS or ./$GIT_DIR_NAME/$WEBPACK_JS"
    echo "# must be copied back to the './svg-to-vectordrawable/src'"
    echo "# directory before deleting ./$GIT_DIR_NAME."
    echo "###########################"
else
    # Clean up
    rm -rf $GIT_DIR_NAME
fi
