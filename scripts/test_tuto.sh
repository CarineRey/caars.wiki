#! /bin/bash

set -euo pipefail

SHARED_DIR=${SHARED_DIR+x}
export CURRENT_DIR=$TUTO_DIR

cd /opt/caars/
git pull && make
cd $CURRENT_DIR

if [[ -n "$SHARED_DIR" ]]
then
echo "SHARED_DIR=$SHARED_DIR"
else
export SHARED_DIR=$HOME/test_tuto
mkdir $SHARED_DIR
cd $SHARED_DIR
echo "SHARED_DIR=$SHARED_DIR"
fi

echo "START Tutorial_quick.sh:"
date
START=$(date +%s)

export SHARED_DIR=$HOME/test_tuto_quick
mkdir $SHARED_DIR
cd $SHARED_DIR
echo "SHARED_DIR=$SHARED_DIR"

bash $CURRENT_DIR/Tutorial_quick.sh

END=$(date +%s)
DIFF=$(( $END - $START ))
echo "It took $DIFF seconds"
echo "END Tutorial_quick.sh:"
date


echo "START Tutorial_byyourself.sh:"
date
START=$(date +%s)

export SHARED_DIR=$HOME/test_tuto_byyourself
mkdir $SHARED_DIR
cd $SHARED_DIR
echo "SHARED_DIR=$SHARED_DIR"

bash $CURRENT_DIR/Tutorial_byyourself.sh

END=$(date +%s)
DIFF=$(( $END - $START ))
echo "It took $DIFF seconds"
echo "END Tutorial_byyourself.sh:"
date
