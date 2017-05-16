#### install sratoolkit
cd /opt/
wget "http://ftp-trace.ncbi.nlm.nih.gov/sra/sdk/2.8.2/sratoolkit.2.8.2-ubuntu64.tar.gz" && tar zxf sratoolkit.2.8.2-ubuntu64.tar.gz && rm sratoolkit.2.8.2-ubuntu64.tar.gz
export PATH=/opt/sratoolkit.2.8.2-ubuntu64/bin/:$PATH

### Ensembl API
cd /opt/
apt-get update
mkdir -p  api_ensembl 
cd api_ensembl
mkdir -p src
cd src
apt-get install -qy --no-install-recommends  libdbi-perl liblist-moreutils-perl libdbd-mysql-perl &
git clone -b bioperl-release-1-6-1 --depth 1 https://github.com/bioperl/bioperl-live.git
git clone https://github.com/Ensembl/ensembl-compara.git
git clone https://github.com/Ensembl/ensembl.git

export PERL5LIB=${PERL5LIB}:${PWD}/bioperl-live
export PERL5LIB=${PERL5LIB}:${PWD}/ensembl-compara/modules
export PERL5LIB=${PERL5LIB}:${PWD}/ensembl/modules
