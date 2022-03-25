FROM debian:bullseye
MAINTAINER Carine Rey carine.rey@ens-lyon.org

RUN apt-get update &&  apt-get install --no-install-recommends -qy wget \
                        git \
                        ca-certificates \
                        xvfb


# Install SRA toolkit
WORKDIR /opt/
RUN wget "https://ftp-trace.ncbi.nlm.nih.gov/sra/sdk/2.8.2/sratoolkit.2.8.2-ubuntu64.tar.gz" && tar zxf sratoolkit.2.8.2-ubuntu64.tar.gz && rm sratoolkit.2.8.2-ubuntu64.tar.gz
ENV PATH /opt/sratoolkit.2.8.2-ubuntu64/bin/:$PATH

# Install Ensembl API
RUN apt-get install --no-install-recommends -qy  \
                        perl \
                        libdbi-perl \
                        liblist-moreutils-perl \
                        libdbd-mysql-perl

WORKDIR /opt/api_ensembl/src
RUN git clone -b release-1-7-2 --depth 1 https://github.com/bioperl/bioperl-live.git &&\
    git clone https://github.com/Ensembl/ensembl-compara.git &&\
    git clone https://github.com/Ensembl/ensembl.git

ENV PERL5LIB /opt/api_ensembl/src/bioperl-live:/opt/api_ensembl/src/ensembl-compara/modules:/opt/api_ensembl/src/ensembl/modules:$PERL5LIB

##### build a working directory
WORKDIR /data
