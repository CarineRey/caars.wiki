#! /bin/bash

set -euo pipefail

export DOCKER_caars=$DOCKER_caars

export SHARED_DIR=$PWD
export ROOT_SHARED_DIR=$PWD
export CURRENT_DIR=$PWD

if [[ -n "$SHARED_DIR" ]]
then
echo "SHARED_DIR=$SHARED_DIR"
else
export SHARED_DIR=$HOME/test_tuto
mkdir $SHARED_DIR
cd $SHARED_DIR
echo "SHARED_DIR=$SHARED_DIR"
fi

echo "START:"
date
START=$(date +%s)

export SHARED_DIR=$ROOT_SHARED_DIR/test_tuto_quick
mkdir -p $SHARED_DIR
cd $SHARED_DIR
echo "SHARED_DIR=$SHARED_DIR"
time bash $CURRENT_DIR/Tutorial_quick.sh &
my_pid_quick=$!



echo "START Tutorial_byyourself.sh:"
export SHARED_DIR=$ROOT_SHARED_DIR/test_tuto_byyourself
mkdir -p $SHARED_DIR
cd $SHARED_DIR
echo "SHARED_DIR=$SHARED_DIR"
time bash $CURRENT_DIR/Tutorial_byyourself.sh &
my_pid_byyourself=$!

wait $my_pid_quick
wait $my_pid_byyourself

END=$(date +%s)
DIFF=$(( $END - $START ))
echo "It took $DIFF seconds"
echo "END:"
date
