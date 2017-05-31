# Tutorial


## Quick installation using Docker

The easiest way to install Amalgam on your computer is with a `Docker`container (*if you don't want to use* `Docker` *and prefer to install Amalgam from source, follow [these instructions](https://github.com/CarineRey/amalgam/blob/master/INSTALL.md)*).

If you don't have `Docker` on your machine, get it [here](https://docs.docker.com/engine/installation/#/install-docker-engine) first. (*Be aware that installation might differ if you're a Linux, a Mac or a Windows user.*) `Docker` will create a local environment on your computer. The main interest of this installation process is that you don't have to install all Amalgam dependencies (such as blast, Trinity...); they all will be packaged within the Amalgam `Docker` image. 



#### Docker starting

We will use the variable $SHARED_DIR as the directory share by your machine and the docker

``` sh
cd /shared/directory
export SHARED_DIR=$PWD

# start the docker
docker run -t -i -e LOCAL_USER_ID=`id -u $USER` -e W_DIR=$SHARED_DIR -v $SHARED_DIR:$SHARED_DIR carinerey/amalgam bash

```

You **must** use:
 *  ``` -v $SHARED_DIR:$SHARED_DIR  ``` to share your working directory between your computer and the virtual environment in the docker container.
Indeed, amalgam builds links with absolute path which will be break if you don't use the same directory tree.

 * ``` -e LOCAL_USER_ID=`id -u $USER` ``` to allow giving user rights on files created in the docker container (you can use sudo rights to become root (``` sudo su - ``` )). If not used, you will have root rights.
 * ``` -e W_DIR=$SHARED_DIR ``` to set the working directory as the shared directory in the docker container.

amalgam will be call directly in the docker container terminal.


## Data acquisition

amalgam needs in input:

*    rna-seq data
*    a sample sheet file describing rna-seq data
*    a directory with family alignments
*    a directory with species-sequence link files
*    a species tree file


### Get RNA-seq data

We will use paired-end data from Mus musculus kidney [(Fushan AA et al., "Gene expression defines natural changes in mammalian lifespan.", Aging Cell, 2015 Feb 9;14(3):352-65)](http://www.ncbi.nlm.nih.gov/pubmed/25677554)

* SRR636918
* (SRR636917)
* (SRR636916)

To reproduce the same analyses as in the paper, use the three archives.

#### Download SRA archive in a directory named rna_seq

use fastq-dump [https://edwards.sdsu.edu/research/fastq-dump/](https://edwards.sdsu.edu/research/fastq-dump/) from sra-toolkit to easily download data from ncbi.


To install sratoolkit:
``` sh
mkdir -p $HOME/bin
cd $HOME/bin
wget "http://ftp-trace.ncbi.nlm.nih.gov/sra/sdk/2.8.2/sratoolkit.2.8.2-ubuntu64.tar.gz" && tar zxf sratoolkit.2.8.2-ubuntu64.tar.gz && rm sratoolkit.2.8.2-ubuntu64.tar.gz
export PATH=$HOME/bin/sratoolkit.2.8.2-ubuntu64/bin/:$PATH
```

To download data:

``` sh
export DATA_DIR=$W_DIR/data/

mkdir -p $DATA_DIR
# download data
cd $DATA_DIR
mkdir -p rna_seq
SRR=SRR636918

##the whole archive
#fastq-dump --split-files -O rna_seq  --defline-seq  "@\$ac_\$si/\$ri" --defline-qual "+" -M 51 $SRR

##A subset
fastq-dump --split-files -O rna_seq  --defline-seq  "@\$ac_\$si/\$ri" --defline-qual "+" -M 51 -N 100000 -X 200000 $SRR

```
2 files will be created for each archive


#### Rename files

``` sh
SRR="SRR636918"
mv rna_seq/"$SRR"_1.fastq  rna_seq/Mus_musculus_1.fq
mv rna_seq/"$SRR"_2.fastq  rna_seq/Mus_musculus_2.fq

# or if you want to use several archives:
cat rna_seq/SRR*_1.fastq > rna_seq/Mus_musculus_1.fq
cat rna_seq/SRR*_2.fastq > rna_seq/Mus_musculus_2.fq
```


Or you can simply get it from [here](data/rna_seq.tar.gz) and put it in $DATA_DIR after decompress it (``` tar xvzf  rna_seq.tar.gz ```)


### Prepare the sample sheet file describing ran seq data

This file is composed of 10 tabulated delimited columns:

*   Sample ID: an unique identifiant (3 capital letters is recommended)
*   Sample species name: the species of the sample
*   Reference species name: Guide species to annotate the sample. (if several, separated by comma)
*   Path for a single-end RNA-seq run : Single fastq file path (if paired data write -)
*   Path for a double-end RNA-seq run : Left fastq file path (if single data write -)
*   Path for a double-end RNA-seq run : Right fastq file path (if single data write -)
*   Strand and type of the RNA-seq run : F,R,RF,FR,US,UP 
     * US/UP: unstranded Single/Paired
     * F/R: single stranded Forward/Reverse
     * RF/FR: paired stranded
*   Run standard pipeline on data : Yes or No  (Build a draft assembly (if not provided) and dispatch sequences in families according similarities)
*   Path to a given trinity assembly : fasta file path of a first draft assembly.
*   Run apytram on data : Yes or No (Use apytram to build an assisted assembly at the family level)
  
Column order is important and colomns names are required.

An example:

id	|species	|ref_species	|path_fastq_single	|path_fastq_left	|path_fastq_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens,Cavia_porcellus	|-	|/shared/directory/data/rna_seq/Mus_musculus_1.fq	|/shared/directory/data/rna_seq/Mus_musculus_2.fq	|UP	|yes	| -	|yes



You can copy it or get it from [here](data/sample_sheet.tsv) and put it in $DATA_DIR

``` sh
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/Tutorial/data/sample_sheet.tsv
```

### Prepare directory with family alignments and a directory with species-sequence link files

We will use gene families form the Ensembl Compara dataset.

We will put all script in a directory called script

``` sh
export SCRIPTS_DIR=$W_DIR/scripts/
mkdir -p $SCRIPTS_DIR
```


#### Install Ensembl API

[http://www.ensembl.org/info/docs/api/api_git.html](http://www.ensembl.org/info/docs/api/api_git.html)

```

cd $HOME/bin
mkdir -p  api_ensembl 
cd api_ensembl
mkdir -p src
cd src

sudo apt-get install -qy libdbi-perl liblist-moreutils-perl libdbd-mysql-perl

git clone -b bioperl-release-1-6-1 --depth 1 https://github.com/bioperl/bioperl-live.git
git clone https://github.com/Ensembl/ensembl-compara.git
git clone https://github.com/Ensembl/ensembl.git


PERL5LIB=${PERL5LIB}:${PWD}/bioperl-live
PERL5LIB=${PERL5LIB}:${PWD}/ensembl-compara/modules
PERL5LIB=${PERL5LIB}:${PWD}/ensembl/modules

```


#### Species choices:

In this tutorial, we will use a subset of gene families from Ensembl for 13 mammals:

Common name |Taxon ID   |Scientific name	| Ensembl Protein Prefix
---| --- | --- | --- 
Armadillo	|9361	|Dasypus_novemcinctus	|ENSDNOP0
Elephant	|9785	|Loxodonta_africana	|ENSLAFP0
Pig	|9823	|Sus_scrofa	|ENSSSCP0
Sheep	|9940	|Ovis_aries	|ENSOARP0
Microbat	|59463	|Myotis_lucifugus	|ENSMLUP0
Cat	|9685	|Felis_catus	|ENSFCAP0
Ferret	|9669	|Mustela\_putorius_furo	|ENSMPUP0
Bushbaby	|30611	|Otolemur_garnettii	|ENSOGAP0
Marmoset	|9483	|Callithrix_jacchus	|ENSCJAP0
Human	|9606	|Homo_sapiens	|ENSP0
Rabbit	|9986	|Oryctolagus_cuniculus	|ENSOCUP0
Guinea Pig	|10141	|Cavia_porcellus	|ENSCPOP0
Squirrel	|43179	|Ictidomys_tridecemlineatus	|ENSSTOP0


We voluntary discarded mouse.

#### Use API to retrieve Family:

The script "Get\_gene\_family\_compara.ok.pl" is available [here](scripts/Get_gene_family_compara.ok.pl).

``` sh
cd $SCRIPTS_DIR
wget https://github.com/CarineRey/amalgam/wiki/Tutorial/scripts/Get_gene_family_compara.ok.pl
```

```sh
# To get given families
cd $DATA_DIR

perl $SCRIPTS_DIR/Get_gene_family_compara.ok.pl -s "Dasypus_novemcinctus,Loxodonta_africana,Sus_scrofa,Ovis_aries,Myotis_lucifugus,Felis_catus,Mustela_putorius_furo,Otolemur_garnettii,Callithrix_jacchus,Homo_sapiens,Oryctolagus_cuniculus,Cavia_porcellus,Ictidomys_tridecemlineatus"  -f ENSGT00550000074800,ENSGT00550000074846,ENSGT00870000136551,ENSGT00870000136549  -g "Homo_sapiens" -r "Mus_musculus" -o $DATA_DIR

# To get all families as in the paper

perl $SCRIPTS_DIR/Get_gene_family_compara.ok.pl -s "Dasypus_novemcinctus,Loxodonta_africana,Sus_scrofa,Ovis_aries,Myotis_lucifugus,Felis_catus,Mustela_putorius_furo,Otolemur_garnettii,Callithrix_jacchus,Homo_sapiens,Oryctolagus_cuniculus,Cavia_porcellus,Ictidomys_tridecemlineatus"  -f all  -g "Homo_sapiens" -r "Mus_musculus" -o $DATA_DIR
```

### Prepare the species tree file


We get Ensembl species tree and we keep only previous species.

```
      /-Loxodonta_africana
   /-|
  |   \-Dasypus_novemcinctus
  |
  |            /-Mustela_putorius_furo
  |         /-|
  |      /-|   \-Felis_catus
--|     |  |
  |   /-|   \-Myotis_lucifugus
  |  |  |
  |  |  |   /-Ovis_aries
  |  |   \-|
  |  |      \-Sus_scrofa
  |  |
   \-|         /-Homo_sapiens
     |      /-|
     |   /-|   \-Callithrix_jacchus
     |  |  |
     |  |   \-Otolemur_garnettii
     |  |
      \-|         /-Mus_musculus
        |      /-|
        |   /-|   \-Ictidomys_tridecemlineatus
        |  |  |
         \-|   \-Cavia_porcellus
           |
            \-Oryctolagus_cuniculus

```

The species tree is available [here](data/species.nw)

``` sh
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/Tutorial/data/species.nw
```
or you can run following lines to build it.

```sh
cd $DATA_DIR
echo "((Loxodonta_africana,Dasypus_novemcinctus),((((Mustela_putorius_furo,Felis_catus),Myotis_lucifugus),(Ovis_aries,Sus_scrofa)),(((Homo_sapiens,Callithrix_jacchus),Otolemur_garnettii),(((Mus_musculus,Ictidomys_tridecemlineatus),Cavia_porcellus),Oryctolagus_cuniculus))));" > species.tree
```


##  Run Amalgam

### Basic usage

#### First check input
```sh
export RUN_DIR=$W_DIR/working_dir
export OUT_DIR=$W_DIR/output_dir
mkdir -p $RUN_DIR $OUT_DIR
cd $RUN_DIR
amalgam_app.byte  --outdir $OUT_DIR/"basic" --sample-sheet $DATA_DIR/sample_sheet.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5  --just-parse-input
```
#### Run all steps
```sh
amalgam_app.byte  --outdir $OUT_DIR/"basic" --sample-sheet $DATA_DIR/sample_sheet.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50  --refineali
```

### Output files

In the directory where you launch amalgam, a directory called ```_bistro``` has been build. It contains all results ordered and named by their ID. IDs are automatically given and are not very "clear" (for instance: 2dc0b68e18f6838b8969cee52d9726c4, 5f5d716bb48acf278015199e73914f5f ...).
This data structure allows checking if a step has ever been made in a previous run, and if it exist, not to run it again, but use it.

Your result are stored in the directory specify by ```--outdir```. All files contain in this output directory are in fact links to their corresponding files in the ```_bistro``` directory  .

In the ```--outdir``` you will find 5 directories:
  * Configuration (contain configuration files about helper and guides sequences)
  * _files (contain links to files in the ```_bistro``` directory )
  * draft_assemblies (contain draft assemblies: raw sequences and cds fro each target species)
  * reconstructed_sequences (contain all sequences reconstructed by amalgam put together)
  * merged_families_dir (contain result for each gene families):
      *  Filter_summary -> Filtering summary (sequences discarding and filter measurement for each sequence)
      *  Sp2Seq_link -> links between sequence names and species
      *  Merged_fasta -> MSA with redundancy removed and filtered
      *  Merged_tree -> gene tree with redundancy removed and filtered
      *  Reconciled_Gene_tree -> reconciled gene tree after redundancy removing
      *  Orthologs -> ortholog relationship definition after reconciliation
      *  DL_events -> Duplication/Losses events
      *  Realigned_fasta -> MSA realigned using reconciled gene tree


### Custom Usages

#### I want to integrate my draft transcriptome withtout RNA-seq data

You can get a draft transcriptome [here](data/draft_transcriptomes.fa) and put it in $DATA_DIR

``` sh
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/Tutorial/data/draft_transcriptomes.fa
```

##### Change the sample sheet by 
id	|species	|ref_species	|path_fastq_single	|path_fastq_left	|path_fastq_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens,Cavia_porcellus	|-	|-	|-	|-	|yes	| /shared/directory/data/draft_transcriptomes.fa	|no

Warning, draft_transcriptomes.fa sequences must be CDSs. UTR will not be trim.

You can copy it or get it from [here](data/sample_sheet.only_draft_transcriptome.tsv) and put it in $DATA_DIR

``` sh
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/Tutorial/data/sample_sheet.only_draft_transcriptome.tsv
```

##### Run Amalgam

```
amalgam_app.byte --outdir $OUT_DIR/only_draft_transcriptome --sample-sheet $DATA_DIR/sample_sheet.only_draft_transcriptome.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50  --refineali
```

#### I want to integrate my draft transcriptome and RNA-seq data

You can get one [here](data/draft_transcriptomes.fa) and put it in $DATA_DIR

##### Change the sample sheet by 
id	|species	|ref_species	|path_fastq_single	|path_fastq_left	|path_fastq_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens,Cavia_porcellus	|-	|-/shared/directory/data/rna_seq/Mus_musculus_1.fq	|/shared/directory/data/rna_seq/Mus_musculus_2.fq	|UP	|yes	| /shared/directory/data/draft_transcriptomes.fa	|no

Warning, draft_transcriptomes.fa sequences must be CDSs. UTR will not be trim.

You can copy it or get it from [here](data/sample_sheet.with_draft_transcriptome.tsv) and put it in $DATA_DIR

``` sh
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/Tutorial/data/sample_sheet.with_draft_transcriptome.tsv
```


##### Run Amalgam

```
amalgam_app.byte --outdir $OUTT_DIR/"with_draft_transcriptomes" --sample-sheet $DATA_DIR/sample_sheet.with_draft_transcriptome.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50  --refineali
```


#### I do not want to build a draft transcriptome but just use the assisted assembler for few families

##### Change the sample sheet by 
id	|species	|ref_species	|path_fastq_single	|path_fastq_left	|path_fastq_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens,Cavia_porcellus	|-	|-/shared/directory/data/rna_seq/Mus_musculus_1.fq	|/shared/directory/data/rna_seq/Mus_musculus_2.fq	|UP	|no	| -	|no


You can copy it or get it from [here](data/sample_sheet.only_assisted.tsv) and put it in $DATA_DIR

``` sh
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/Tutorial/data/sample_sheet.only_assisted.tsv
```

##### Run Amalgam

```
amalgam_app.byte --outdir $OUT_DIR/"only_assisted" --sample-sheet $DATA_DIR/sample_sheet.only_assisted.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50  --refineali
```


#### I want to refine my MSA or predict homology relationship

##### Change the sample sheet by 
id	|species	|ref_species	|path_fastq_single	|path_fastq_left	|path_fastq_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---

You can copy it or get it from [here](data/sample_sheet.nornaseq.tsv) and put it in $DATA_DIR

``` sh
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/Tutorial/data/sample_sheet.nornaseq.tsv
```

##### Run Amalgam

```
amalgam_app.byte --outdir $OUT_DIR/nornaseq --sample-sheet $DATA_DIR/sample_sheet.nornaseq.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --refineali
```