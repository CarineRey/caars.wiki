FROM debian:jessie
MAINTAINER Carine Rey carine.rey@ens-lyon.org

RUN apt-get update &&  apt-get install --no-install-recommends -qy wget \
                        git \
# Install Ensembl API   
                        perl=5.20.2-3+deb8u9 \
                        libdbi-perl \
                        liblist-moreutils-perl \
                        libdbd-mysql-perl \
                        ca-certificates \
                        xvfb


# Install SRA toolkit
WORKDIR /opt/
RUN wget "http://ftp-trace.ncbi.nlm.nih.gov/sra/sdk/2.8.2/sratoolkit.2.8.2-ubuntu64.tar.gz" && tar zxf sratoolkit.2.8.2-ubuntu64.tar.gz && rm sratoolkit.2.8.2-ubuntu64.tar.gz
ENV PATH /opt/sratoolkit.2.8.2-ubuntu64/bin/:$PATH

# Install Ensembl API
RUN apt-get install --no-install-recommends -qy  
WORKDIR /opt/api_ensembl/src
RUN git clone -b bioperl-release-1-6-1 --depth 1 https://github.com/bioperl/bioperl-live.git &&\
    git clone https://github.com/Ensembl/ensembl-compara.git &&\
    git clone https://github.com/Ensembl/ensembl.git

ENV PERL5LIB /opt/api_ensembl/src/bioperl-live:/opt/api_ensembl/src/ensembl-compara/modules:/opt/api_ensembl/src/ensembl/modules:$PERL5LIB


##### install gosu
WORKDIR /usr/sbin/
RUN apt-get update &&  apt-get install --no-install-recommends -qy curl 
RUN gpg --keyserver ha.pool.sks-keyservers.net --recv-keys B42F6819007F00F88E364FD4036A9C25BF357DD4
RUN curl -o /usr/sbin/gosu -SL "https://github.com/tianon/gosu/releases/download/1.4/gosu-$(dpkg --print-architecture)" \
    && curl -o /usr/sbin/gosu.asc -SL "https://github.com/tianon/gosu/releases/download/1.4/gosu-$(dpkg --print-architecture).asc" \
    && gpg --verify /usr/sbin/gosu.asc \
    && rm /usr/sbin/gosu.asc \
&& chmod +x /usr/sbin/gosu

##### install entrypoint
ADD entrypoint.sh /usr/local/bin/entrypoint.sh

##### build a working directory
WORKDIR /data
ENTRYPOINT ["bash", "/usr/local/bin/entrypoint.sh"]
