#! /bin/bash

set -euo pipefail

usage() { echo "-t <options_caars|prep_data|options_caars_and_prep_data>";
          echo "-d <caars|caars_dev|caars_dev:tag> ";
          echo "-s SCRIPTS_DIR";
          echo $1
          exit 1;
        }

while getopts ":d:t:s:" option; do
    case "${option}" in
        d)
            d=${OPTARG}
            [[ "$d" == "caars" || "$d" == "caars_dev:"* ]] || [ "$d" == "caars_dev" ] || usage "(d)"
            ;;
        t)
            t=${OPTARG}
            [[ "$t" == "options_caars" || "$t" == "prep_data" || "$t" == "options_caars_and_prep_data"  ]] || usage
            ;;
        s)
            s=${OPTARG}
            ;;
        *)
            usage
            ;;
    esac
done
shift $((OPTIND-1))


if [ -z "${d}" ] || [ -z "${t}" ] || [ -z "${s}" ]
then
    usage
fi




export DOCKER_caars=$d
export SCRIPTS_DIR=$s/
echo "d = ${DOCKER_caars}"
echo "t = ${t}"
echo "SCRIPTS_DIR = ${SCRIPTS_DIR}"

ls -l $SCRIPTS_DIR/*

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


if [[ "$t" == "options_caars" || "$t" == "options_caars_and_prep_data" ]]
then

echo "START Tutorial_quick.sh:"
export SHARED_DIR=$ROOT_SHARED_DIR/test_tuto_quick
mkdir -p $SHARED_DIR
cd $SHARED_DIR
echo "SHARED_DIR=$SHARED_DIR"
time bash $SCRIPTS_DIR/Tutorial_quick.sh &
my_pid_quick=$!

wait $my_pid_quick

fi


if [[ "$t" == "prep_data" || "$t" == "options_caars_and_prep_data" ]]
then

echo "START Tutorial_byyourself.sh:"
export SHARED_DIR=$ROOT_SHARED_DIR/test_tuto_byyourself
mkdir -p $SHARED_DIR
cd $SHARED_DIR
echo "SHARED_DIR=$SHARED_DIR"


time bash $SCRIPTS_DIR/Tutorial_byyourself.sh &
my_pid_byyourself=$!

wait $my_pid_byyourself

fi


END=$(date +%s)
DIFF=$(( $END - $START ))
echo "It took $DIFF seconds"
echo "END:"
date
