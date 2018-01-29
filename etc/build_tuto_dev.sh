#!/bin/bash

set -euo pipefail +o nounset


IMAGE_NAME=caars_tuto_prep_data_dev
DOCKERFILE_DIR=caars_tuto_dev
TAG=":"
TAG=""
REPO=carinerey/$IMAGE_NAME$TAG
docker build -t $REPO $DOCKERFILE_DIR


#cp -r ../utils $DOCKERFILE_DIR
docker build -t $REPO $DOCKERFILE_DIR
#rm -r $DOCKERFILE_DIR/utils

push_flag=$1

if [[ $push_flag == "push_yes" ]]
then
    docker push $REPO
fi
