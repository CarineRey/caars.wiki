### Ensembl API

apt-get update
mkdir -p  api_ensembl 
cd api_ensembl
mkdir -p src
cd src
git clone -b bioperl-release-1-6-1 --depth 1 https://github.com/bioperl/bioperl-live.git
git clone https://github.com/Ensembl/ensembl-compara.git
git clone https://github.com/Ensembl/ensembl.git

export PERL5LIB=${PERL5LIB}:${PWD}/bioperl-live
export PERL5LIB=${PERL5LIB}:${PWD}/ensembl-compara/modules
export PERL5LIB=${PERL5LIB}:${PWD}/ensembl/modules

apt-get install -qy --no-install-recommends  libdbi-perl liblist-moreutils-perl libdbd-mysql-perl
