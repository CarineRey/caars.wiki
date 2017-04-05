# Tutorial


## Quick installation

To avoid to install all Amalgam dependencies, we will use the amalgam docker container.

If you have not docker on your machine, get it here [https://docs.docker.com/engine/installation/#/install-docker-engine](https://docs.docker.com/engine/installation/#/install-docker-engine).


## Docker starting

We will use the variable $ROOT_DIR as the directory share by your machine and the docker

``` sh
export ROOT_DIR=/root/directory

# start the docker
docker run -t -i -v $ROOT_DIR:$ROOT_DIR carinerey/amalgam
export ROOT_DIR=/root/directory
```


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

#### Download SRA archive in a directory named rna_seq

use fastq-dump [https://edwards.sdsu.edu/research/fastq-dump/](https://edwards.sdsu.edu/research/fastq-dump/) from sra-toolkit to easily download data from ncbi.
export DATA_DIR=$ROOT_DIR/data/

``` sh
# download data
cd $DATA_DIR
mkdir -p rna_seq
SRR=SRR636918

#All archive 
fastq-dump --split-files -O rna_seq2  --defline-seq  "@\$ac_\$si/\$ri" --defline-qual "+" -M 51 $SRR

#A subset
fastq-dump --split-files -O rna_seq2  --defline-seq  "@\$ac_\$si/\$ri" --defline-qual "+" -M 51 -N 1000000 -X 2000000 $SRR

```
2 files will be created for each archive


#### Rename files

``` sh
SRR="SRR636918"
mv rna_seq/"$SRR"_1.fastq > rna_seq/Mus_musculus_1.fq
mv rna_seq/"$SRR"_2.fastq > rna_seq/Mus_musculus_2.fq
```


Or you can simply get it from [here](data/rna_seq.tar.gz) and put it in $DATA_DIR after decompress it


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
AMM	|Mus_musculus	|Homo_sapiens,Cavia_porcellus	|-	|/root/directory/data/rna_seq/Mus_musculus_1.fq	|/root/directory/data/rna_seq/Mus_musculus_1.fq	|UP	|yes	| -	|yes



You can copy it or get it from [here](data/sample_sheet.tsv) and put it in $DATA_DIR

### Prepare directory with family alignments and a directory with species-sequence link files

We will use gene families form the Ensembl Compara dataset.


#### Install Ensembl API

```
http://www.ensembl.org/info/docs/api/api_git.html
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


We voluntary discard mouse.



#### Use API to retrieve Family

the script "Get\_gene\_family\_compara.ok.pl" is available [here](scripts/Get_gene_family_compara.ok.pl)

```
# To get given families

perl Get_gene_family_compara.ok.pl -s "Dasypus_novemcinctus,Loxodonta_africana,Sus_scrofa,Ovis_aries,Myotis_lucifugus,Felis_catus,Mustela_putorius_furo,Otolemur_garnettii,Callithrix_jacchus,Homo_sapiens,Oryctolagus_cuniculus,Cavia_porcellus,Ictidomys_tridecemlineatus"  -f ENSGT00870000136551,ENSGT00870000136549,ENSGT00870000136537,ENSGT00870000136536  -g "Homo_sapiens" -r "Mus_musculus" -o $DATA_DIR

# To get all families

perl Get_gene_family_compara.ok.pl -s "Dasypus_novemcinctus,Loxodonta_africana,Sus_scrofa,Ovis_aries,Myotis_lucifugus,Felis_catus,Mustela_putorius_furo,Otolemur_garnettii,Callithrix_jacchus,Homo_sapiens,Oryctolagus_cuniculus,Cavia_porcellus,Ictidomys_tridecemlineatus"  -f all  -g "Homo_sapiens" -r "Mus_musculus" -o $DATA_DIR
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

The species tree is available [here](data/species.nw) or you can run following lines to build it.

```
cd $DATA_DIR
echo "((Loxodonta_africana,Dasypus_novemcinctus),((((Mustela_putorius_furo,Felis_catus),Myotis_lucifugus),(Ovis_aries,Sus_scrofa)),(((Homo_sapiens,Callithrix_jacchus),Otolemur_garnettii),(((Mus_musculus,Ictidomys_tridecemlineatus),Cavia_porcellus),Oryctolagus_cuniculus))));" > species.tree
```


##  Run Amalgam

### First check input

```
export W_DIR=$ROOT_DIR/w_dir
export OUT_DIR=$ROOT_DIR/output_dir
mkdir -p $W_DIR $OUT_DIR
cd $ W_DIR
amalgam_app.byte --amalgam_app.byte  --outdir $OUTPUT_DIR --sample-sheet $DATA_DIR/sample_sheet.tsv --species-tree $DATA_DIR/species_tree.nw --alignment-dir $DATA_DIR/gene_fams/ --seq2sp-dir $DATA_DIR/sp2seq_links/ --np 2 --memory 5  --just-parse-input true
```

### Run all
```
amalgam_app.bytes --amalgam_app.byte  --outdir $OUTPUT_DIR --sample-sheet $DATA_DIR/sample_sheet.tsv --species-tree $DATA_DIR/species_tree.nw --alignment-dir $DATA_DIR/gene_fams/ --seq2sp-dir $DATA_DIR/sp2seq_links/ --np 2 --memory 5 --mpast 50  --refineali true
```





