#! /bin/bash

set -euo pipefail


if [ -n "$SHARED_DIR" ]
then
echo "SHARED_DIR=$SHARED_DIR"
else
export SHARED_DIR=$HOME
echo "SHARED_DIR=$SHARED_DIR"
fi

echo "START Tutorial_quick.sh:"
date
START=$(date +%s)

mkdir -p $WORKING_DIR
cd $WORKING_DIR

bash Tutorial_quick.sh

END=$(date +%s)
DIFF=$(( $END - $START ))
echo "It took $DIFF seconds"
echo "END Tutorial_quick.sh:"
date


echo "START Tutorial_byyourself.sh:"
date
START=$(date +%s)

mkdir -p $WORKING_DIR
cd $WORKING_DIR

bash Tutorial_quick.sh

END=$(date +%s)
DIFF=$(( $END - $START ))
echo "It took $DIFF seconds"
echo "END Tutorial_byyourself.sh:"
date
