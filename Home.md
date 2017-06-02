* [Preamble](home#preamble)
* [Quick start](home#quick-start)
* [Installing](home#installing-amalgam)
   * [Using Docker](home#with-docker)
   * [From source (Without Docker)](home#from-source)
* [What does Amalgam  work?](home#how-does-amalgam-work)
   * [Graphical representation of what amalgam does](home#amalgam-overview)


# Preamble

With Amalgam you can at the same time both assemble **and** annotate transcripts. The assembly is facilitated by using guide taxa (*i. e.* sister species that can be highly divergent). The transcripts are then inserted in user-provided multi-species alignments. Gene trees are subsequently inferred and the annotation is performed using the phylogenetic information in the trees.

# Installing Amalgam

Amalgam uses a lot of dependencies (such as BLAST, Trinity...). In order to avoid installing all of these dependencies on your machine, we suggest you to use `Docker`. `Docker` will create a local environment on your computer that will contain all Amalgam dependencies; they all will be packaged within the Amalgam `Docker` image (*If you don't want to use* `Docker` *and prefer to install Amalgam from source, follow [these instructions](https://github.com/CarineRey/amalgam/blob/master/INSTALL.md)*).

If you don't have `Docker` on your machine, get it [here](https://docs.docker.com/engine/installation/#/install-docker-engine) first. (*Be aware that installation might differ if you're a Linux, a Mac or a Windows user.*) 


## Using Docker: the easy way (several seconds to a few minutes)

We will use the `Docker` image named `carinerey/amalgam`. This image will be run in a `Docker` container on your local machine (this container is a closed environment where Amalgam and all its dependencies are already installed).

In order to interact with the `Docker` container environment, you first need to create a shared directory on your machine (that will be used for the interaction between the `Docker` container and your machine).


``` R
# ON YOUR MACHINE

mkdir /home/crey/shared/     # whatever directory
cd /home/crey/shared/ 
```

We can now start the `Docker` container with the image `carinerey/amalgam`.

``` R
# ON YOUR MACHINE

export SHARED_DIR=$PWD      # We will use the variable $SHARED_DIR as the path shared by your machine and the docker
# start the docker named carinerey/amalgam
# the first image download can take several minutes (around 2Go)
# loading the image the next times should take a few seconds
docker run -t -i -e LOCAL_USER_ID=`id -u $USER` -e SHARED_DIR=$SHARED_DIR -v $SHARED_DIR:$SHARED_DIR carinerey/amalgam bash 

# "-e LOCAL_USER_ID=`id -u $USER`"    will ensure that you have all permissions on files created in the `Docker` container
# "-e SHARED_DIR=$SHARED_DIR"         exports the variable $SHARED_DIR in Docker container (that we will use later)
```

*Please note that *`SHARED_DIR`* **must** contain an absolute path – as we did here. Indeed, Amalgam builds links with absolute path. These links will be broken if you don't use the same directory tree*.


Great! You just entered the `Docker` container. You can see that the prompter just changed and looks something like `user_amalgam@e3921d1820bf:shared$`. **_All commands that follow will be executed from the terminal in the_** `Docker` **_container._** (To exit the `Docker` container, simply type `exit`.)

*(If you installed Amalgam without* `Docker`*, you remain on your local machine and must just *`export SHARED_DIR=$PWD`*.)*



# Quick start

Go to the [Tutorial](Tutorial) page to have usage examples.

## Easy Installation (With Docker)

## From source

The easiest way to install Amalgam on your computer is with a `Docker`container but if you don't want to (or you can't)  use * `Docker` *  you can install Amalgam from source, follow [these instructions](https://github.com/CarineRey/amalgam/blob/master/INSTALL.md)*).

# How does amalgam work ?

## Amalgam overview
[[pipeline_fig_wiki.png]]

More detailed implementation can be found [here](Detailed-implementation-not-ok)






