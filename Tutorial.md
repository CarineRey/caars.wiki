
   * [1. Installing Amalgam](#1-installing-amalgam)
      * [1.1. Using Docker: the easy way (several seconds to a few minutes)](#11-using-docker-the-easy-way-several-seconds-to-a-few-minutes)
      * [1.2. On your local machine (without docker)](#12-on-your-local-machine-without-docker)
   * [2. Running Amalgam: example on mouse test data](#2-running-amalgam-example-on-mouse-test-data)
      * [2.1. Data acquisition](#21-data-acquisition)
         * [2.1.1. Get RNA-Seq data](#211-get-rna-seq-data)
            * [2.1.1.1. Download SRA archive in a directory named $DATA_DIR](#2111-download-sra-archive-in-a-directory-named-data_dir)
            * [2.1.1.2. Install full data (if interested in reproducing the paper results)](#2112-install-full-data-if-interested-in-reproducing-the-paper-results)
         * [2.1.2. Prepare the sample sheet file describing RNA-Seq data](#212-prepare-the-sample-sheet-file-describing-rna-seq-data)
         * [2.1.3. Prepare 2 directories (i) with gene family alignments and (ii) with species-sequence link files](#213-prepare-2-directories-i-with-gene-family-alignments-and-ii-with-species-sequence-link-files)
            * [2.1.3.1. Gene family downloading from Ensembl API](#2131-gene-family-downloading-from-ensembl-api)
         * [2.1.4. Prepare the species tree file](#214-prepare-the-species-tree-file)
      * [2.2. Running Amalgam](#22-running-amalgam)
         * [2.2.1. Most frequent usage](#221-most-frequent-usage)
            * [2.2.1.1. First step: check input files (OPTIONAL but highly recommended)](#2211-first-step-check-input-files-optional-but-highly-recommended)
            * [2.2.1.2. Second step: run Amalgam](#2212-second-step-run-amalgam)
         * [2.2.2. You made it! Now, how to interpret and use Amalgam output?](#222-you-made-it-now-how-to-interpret-and-use-amalgam-output)
            * [2.2.2.1 What are the output files?](#2221-what-are-the-output-files)
            * [2.2.2.2. How to use Amalgam results?](#2222-how-to-use-amalgam-results)
            * [2.2.2.3. I used Docker to run Amalgam: can I exit the Docker container without losing my results? Where are the results on my local machine?](#2223-i-used-docker-to-run-amalgam-can-i-exit-the-docker-container-without-losing-my-results-where-are-the-results-on-my-local-machine)
   * [3. Going further with Amalgam: playing around with Amalgam possibilities](#3-going-further-with-amalgam-playing-around-with-amalgam-possibilities)
      * [3.1. I just have a transcriptome assembly and no RNA-Seq data: can I still use Amalgam?](#31-i-just-have-a-transcriptome-assembly-and-no-rna-seq-data-can-i-still-use-amalgam)
      * [3.2. I want to use Amalgam on my RNA-Seq data but I already have a transcriptome: can I use it?](#32-i-want-to-use-amalgam-on-my-rna-seq-data-but-i-already-have-a-transcriptome-can-i-use-it)
      * [3.3. I do not want to build a whole-transcriptome but just use the assisted assembler for specific families: is it possible?](#33-i-do-not-want-to-build-a-whole-transcriptome-but-just-use-the-assisted-assembler-for-specific-families-is-it-possible)
      * [3.4. In Amalgam documentation, it is said that we can use multiple guide species and RNA-Seq data coming from different species: how to do this?](#34-in-amalgam-documentation-it-is-said-that-we-can-use-multiple-guide-species-and-rna-seq-data-coming-from-different-species-how-to-do-this)
      * [3.5. I already have multiple-sequence alignments; I want to use Amalgam tools to refine my alignments but I have neither RNA-Seq data nor transcriptome](#35-i-already-have-multiple-sequence-alignments-i-want-to-use-amalgam-tools-to-refine-my-alignments-but-i-have-neither-rna-seq-data-nor-transcriptome)


------

With Amalgam you can at the same time both assemble **and** annotate transcripts. The assembly is facilitated by using guide taxa (*i. e.* sister species that can be highly divergent). The transcripts are then inserted in user-provided multi-species alignments. Gene trees are subsequently inferred and the annotation is performed using the phylogenetic information in the trees.

In this tutorial we will assemble and annotate a mouse test RNA-Seq dataset.

# 1. Installing Amalgam

Amalgam uses a lot of dependencies (such as BLAST, Trinity...). In order to avoid installing all of these dependencies on your machine, we suggest you to use `Docker`. `Docker` will create a local environment on your computer that will contain all Amalgam dependencies; they all will be packaged within the Amalgam `Docker` image. Of course, you can also use Amalgam without `Docker`.

## 1.1 Using Docker: the easy way (several seconds to a few minutes)

If you don't have `Docker` on your machine, get it [here](https://docs.docker.com/engine/installation/#/install-docker-engine) first. (*Be aware that installation might differ if you're a Linux, a Mac or a Windows user.*) 

We will use the `Docker` image named `carinerey/amalgam`. This image will be run in a `Docker` container on your local machine (this container is a closed environment where Amalgam and all its dependencies are already installed).

In order to interact with the `Docker` container environment, you first need to create a shared directory on your machine (that will be used for the interaction between the `Docker` container and your machine).


``` R
# ON YOUR MACHINE

mkdir /home/crey/shared/     # whatever directory
cd /home/crey/shared/ 
```

We can now start the `Docker` container with the image `carinerey/amalgam_tuto`, which is the image `carinerey/amalgam` where we added 2 dependencies needed for this tutorial. (`sratoolkit` and the `Ensembl API`)

``` R
# ON YOUR MACHINE

export SHARED_DIR=$PWD      # We will use the variable $SHARED_DIR as the path shared by your machine and the docker
# start the docker named carinerey/amalgam_tuto
# the first image download can take several minutes (around 2Go)
# loading the image the next times should take a few seconds
docker run -t -i -e LOCAL_USER_ID=`id -u $USER` -e SHARED_DIR=$SHARED_DIR -v $SHARED_DIR:$SHARED_DIR carinerey/amalgam_tuto bash 

# "-e LOCAL_USER_ID=`id -u $USER`"    will ensure that you have all permissions on files created in the `Docker` container
# "-e SHARED_DIR=$SHARED_DIR"         exports the variable $SHARED_DIR in Docker container (that we will use later)
```

*Please note that* `SHARED_DIR` ***must** contain an absolute path – as we did here. Indeed, Amalgam builds links with absolute path. These links will be broken if you don't use the same directory tree*.


Great! You just entered the `Docker` container. You can see that the prompter just changed and looks something like `user_amalgam@e3921d1820bf:shared$`. **_All commands that follow will be executed from the terminal in the_** `Docker` **_container._** (To exit the `Docker` container, simply type `exit`.)



## 1.2. On your local machine (without Docker)

If you don't want to use `Docker` and prefer to install Amalgam from source, follow [these instructions](https://github.com/CarineRey/amalgam/blob/master/INSTALL.md).

*To follow the tutorial, after install Amalgam and its dependencies, you must just have the export the environment variable* `$SHARED_DIR` *.*

``` R
# ON YOUR MACHINE
mkdir /home/crey/working_dir/     # whatever directory
cd /home/crey/working_dir/ 
export SHARED_DIR=$PWD      # We will use the variable $SHARED_DIR as the path to your working directory
```

# 2. Running Amalgam: example on mouse test data

Now that installation is complete, we can run Amalgam. We first need to collect the input data. Amalgam needs as input 5 items (full description of each item is below):

1.    RNA-Seq data from one or several species
2.    a sample sheet file describing RNA-Seq data
3.    a directory with gene family alignments
4.    a directory with species-sequence link files
5.    a species tree file


## 2.1. Data acquisition

### 2.1.1. Get RNA-Seq data

RNA-Seq data in Amalgam can be from one or multiple model or non-model species and can be single- or paired-end (stranded or not). Input files must be in `fastq` or `fasta` format. In this tutorial, we will use a subset of a paired-end unstranded RNA-Seq library from *Mus musculus* kidney (available in the [SRA database](https://trace.ncbi.nlm.nih.gov/Traces/sra/sra.cgi?view=search_seq_name) from [Fushan AA *et al.* (2015)](http://www.ncbi.nlm.nih.gov/pubmed/25677554)):

#### 2.1.1.1. Download SRA archive in a directory named `$DATA_DIR`

To get the test data, simply run in your `Docker` container terminal:

``` R
# IN THE DOCKER CONTAINER

export DATA_DIR=$SHARED_DIR/data/    # create a variable DATA_DIR which contains the path to all input data
mkdir -p $DATA_DIR
cd $DATA_DIR
# download and unzip data in DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/rna_seq.tar.gz && tar xvzf rna_seq.tar.gz
```

This dataset is just a subset of the SRA `SRR636918` archive. It is much enough for this tutorial. However, if you want to retrieve the full archive, you must use [`fastq-dump`](https://edwards.sdsu.edu/research/fastq-dump/) from `sra-toolkit`. *To reproduce the same analyses as in the paper, use in addition SRR636917 and SRR636916.*

##### 2.1.1.2. Install full data (if interested in reproducing the paper results)

** Note that `sratoolkit` is already install in the** `carinerey/amalgam_tuto` **image but not in**  `carinerey/amalgam` **image . **

Then, just download data:

``` R
export DATA_DIR=$SHARED_DIR/data/
mkdir -p $DATA_DIR
# download data
cd $DATA_DIR
mkdir -p rna_seq
for SRR in SRR636918 SRR636917 SRR636916
do

## Download the whole archive $SRR
fastq-dump --split-files -O rna_seq  --defline-seq  "@\$ac_\$si/\$ri" --defline-qual "+" -M 51 -X 10 -N 20 $SRR

done

```
*Note that 2 files will be created for each archive.*

If you want to download just a subset of an archive you can use the  `-X`  and `-N` options of `fastq-dump`.
For example:

``` R
for SRR in SRR636918 SRR636917 SRR636916
do
## Download a subset of the archive $SRR
fastq-dump --split-files -O rna_seq  --defline-seq  "@\$ac_\$si/\$ri" --defline-qual "+" -M 51 -X 100000 -N 200000 $SRR
done
```

#### 2.1.1.3. Rename the RNA-Seq libraries files

Now, we rename the files:

``` sh
cd $DATA_DIR
cat rna_seq/SRR*_1.fastq > rna_seq/Mus_musculus_1.fq
cat rna_seq/SRR*_2.fastq > rna_seq/Mus_musculus_2.fq
```


### 2.1.2. Prepare the sample sheet file describing RNA-Seq data

This file contains the information describing RNA-Seq data and associates each sample file to some characteristics. This file is composed of 10 tab-delimited columns:

1.  **Sample ID:** a unique identifier describing the sample (such as `AMM` for **A**malgam _**M**us_ _**M**usculus_). This will be the prefix of all sequences.
2.  **Sample species name** (here, `Mus_musculus`)
3.  **Reference species name:** Guide species to annotate the sample (if several, separated by comma) (here, `Homo_sapiens`)
4.   **Path for a SE RNA-Seq file:** `/path/to/my/SE/single.fastq` or `/path/to/my/SE/single.fasta`  (if PE data write: `-`). Format are automatically detected, used extension in `.fasta`, `.fa`, `.fastq` or `.fq`.
5.   **Path for a left PE RNA-Seq file:** `/path/to/my/PE/data.R1.fastq` or `/path/to/my/PE/data.R1.fasta` (if SE data write: `-`). Format are automatically detected, used extension in `.fasta`, `.fa`, `.fastq` or `.fq`.
6.   **Path for a right PE RNA-Seq file:** `/path/to/my/PE/data.R2.fastq` or `/path/to/my/PE/data.R2.fasta` (if SE data write: `-`). Format are automatically detected, used extension in `.fasta`, `.fa`, `.fastq` or `.fq`.
7.   **Strand and type of the RNA-Seq run:** `F`,`R`,`RF`,`FR`,`US`or `UP` 
     * `US`/`UP`: unstranded SE/PE
     * `F`/`R`: SE stranded Forward/Reverse
     * `RF`/`FR`: PE stranded
8.   **Run standard pipeline on data:** `Yes` or `No`  (if `Yes` (typical case), this builds a draft whole-transcriptome assembly (if not provided in column 9) and dispatches sequences in families according to sequence similarities. (see Amalgam overview))
9.   **Path to a given draft assembly:** `/path/to/my/fasta/draft/assembly.fa` (UTRs have to removed, CDS only!)
10.  **Run assisted assembly on data:** `Yes` or `No` (if `Yes` (typical case), this builds an assisted assembly by gene family using guide sequences from this given gene family as baits (see Amalgam overview))
  
**Column order is important and column names are required.**

Here is an example table:

id	|species	|ref_species	|path_fastx_single	|path_fastx_left	|path_fastx_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens	|-	|/home/crey/shared/data/rna_seq/Mus_musculus_1.fq	|/home/crey/shared/data/rna_seq/Mus_musculus_2.fq	|UP	|yes	| -	|yes


You can copy this example table or get it from [here](data/sample_sheet.tsv) and put it in `$DATA_DIR`.

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/sample_sheet.tsv
```

### 2.1.3. Prepare 2 directories (i) with gene family alignments and (ii) with species-sequence link files

Here we retrieve the existing gene families that will be used in Amalgam. In this tutorial, we will use some gene families from the Ensembl Compara dataset (but in real life you can use other nucleotide level multispecies alignments, from public or in-house databases). To speed up the process, in this tutorial we subset the Compara dataset to keep only 13 Mammal representatives (we voluntary discarded mouse).

Common name |Taxon ID   |Scientific name	
---| --- | --- 
Armadillo	|9361	|Dasypus_novemcinctus	
Elephant	|9785	|Loxodonta_africana	
Pig	|9823	|Sus_scrofa	
Sheep	|9940	|Ovis_aries	
Microbat	|59463	|Myotis_lucifugus	
Cat	|9685	|Felis_catus	
Ferret	|9669	|Mustela\_putorius_furo	
Bushbaby	|30611	|Otolemur_garnettii	
Marmoset	|9483	|Callithrix_jacchus	
Human	|9606	|Homo_sapiens	
Rabbit	|9986	|Oryctolagus_cuniculus	
Guinea Pig	|10141	|Cavia_porcellus	
Squirrel	|43179	|Ictidomys_tridecemlineatus	


The fast way to get the subset of families with only sequences from the 13 species listed above (useful for this tutorial) is to run:

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/MSA.tar.gz && tar xvzf MSA.tar.gz
wget https://github.com/CarineRey/amalgam/wiki/data/Seq2SpTable.tar.gz && tar xvzf Seq2SpTable.tar.gz
```


If ever you wanted to use other gene families, you can also download them directly from the Ensembl API using some scripts (see below). 

#### 2.1.3.1. Gene family downloading from Ensembl API


** Note that the Ensembl API is already install in the** `carinerey/amalgam_tuto` **image but not in**  `carinerey/amalgam` **image . **

(See [here](http://www.ensembl.org/info/docs/api/api_git.html) for more information on Ensembl API.)

First, create a directory to keep the scripts.

``` R
export SCRIPTS_DIR=$SHARED_DIR/scripts/
mkdir -p $SCRIPTS_DIR
```

The script `Get_gene_family_compara.ok.pl` is available [here](scripts/Get_gene_family_compara.ok.pl).
    
``` R
cd $SCRIPTS_DIR
wget https://github.com/CarineRey/amalgam/wiki/scripts/Get_gene_family_compara.ok.pl

# To get given families
cd $DATA_DIR

perl $SCRIPTS_DIR/Get_gene_family_compara.ok.pl -s "Dasypus_novemcinctus,Loxodonta_africana,Sus_scrofa,Ovis_aries,Myotis_lucifugus,Felis_catus,Mustela_putorius_furo,Otolemur_garnettii,Callithrix_jacchus,Homo_sapiens,Oryctolagus_cuniculus,Cavia_porcellus,Ictidomys_tridecemlineatus"  -f ENSGT00550000074800,ENSGT00550000074846,ENSGT00870000136551,ENSGT00870000136549  -g "Homo_sapiens" -o $DATA_DIR

# To get all families as in the paper

perl $SCRIPTS_DIR/Get_gene_family_compara.ok.pl -s "Dasypus_novemcinctus,Loxodonta_africana,Sus_scrofa,Ovis_aries,Myotis_lucifugus,Felis_catus,Mustela_putorius_furo,Otolemur_garnettii,Callithrix_jacchus,Homo_sapiens,Oryctolagus_cuniculus,Cavia_porcellus,Ictidomys_tridecemlineatus" -f all  -g "Homo_sapiens" -o $DATA_DIR
```

After running this script, 2 directories are created that contain (i) gene family alignements (in `$DATA_DIR/MSA`) and (ii) the sequence-species links (in `$DATA_DIR/Seq2SpTable`).

### 2.1.4. Prepare the species tree file

We finally need a last input file for Amalgam: the **species tree file**. Here, we get the Ensembl Compara species tree and we keep only 14 previous species (mouse included).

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

The species tree is available [here](data/species.tree)

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/species.tree
```

## 2.2. Running Amalgam

### 2.2.1. Most frequent usage

#### 2.2.1.1. First step: check input files (OPTIONAL but highly recommended)

Data verification can be useful in order to avoid running Amalgam for hours before getting a bug (*e. g.* because of misspelling of a file name).

``` R
export RUN_DIR=$SHARED_DIR/amalgam_dir
export OUT_DIR=$SHARED_DIR/amalgam_dir/output
mkdir -p $RUN_DIR $OUT_DIR
cd $RUN_DIR
amalgam_app.byte  --outdir $OUT_DIR --sample-sheet $DATA_DIR/sample_sheet.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --just-parse-input
```

*No error message should appear; if ever this happens, the error messages should guide you towards the problematic input file(s). If the problem persists, please contact me: carine.rey [at] ens-lyon.fr.*


#### 2.2.1.2. Second step: run Amalgam

You can now run Amalgam, hurrah! \\o/ This should take several minutes on your machine.

``` R
amalgam_app.byte  --outdir $OUT_DIR --sample-sheet $DATA_DIR/sample_sheet.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50
```

`--mpast` is the most useful Amalgam option. It stands for "minimum percentage of alignment on the sister taxon". If set to `50`, all sequences that correspond to a coverage of less than 50% compared to the sister sequence in the gene tree won't be output. This option allows filtering of low quality sequences.

**For more information on Amalgam options, run** `amalgam_app.byte -h`**.**

*Note that Amalgam "remembers" what has already been runned. In the directory where you launched Amalgam, a directory called* `_AmalgamCache` *has been built.* `_AmalgamCache` *contains all cache files ordered and named by their ID. IDs are automatically given and are not "user-understandable" (for instance: 2dc0b68e18f6838b8969cee52d9726c4, 5f5d716bb48acf278015199e73914f5f ...). This data structure allows checking if a step has ever been made in a previous run; if some cache file(s) exist, the corresponding step(s) will not be run again by Amalgam.*

### 2.2.2. You made it! Now, how to interpret and use Amalgam output?

#### 2.2.2.1 What are the output files?


Amalgam results are stored in the directory specified by `--outdir`. All files contained in this output directory are in fact links to their corresponding files in the `_AmalgamCache` directory (you don't need to access the `_AmalgamCache` directory but it must be in the shared directory between the `Docker` container and your local machine).

In the `outdir` you will find 4 directories and 2 files. **All these directories are created at the very end of the Amalgam process. Hence, do not worry if no file appears in the output whan launching Amalgam.** Only 3 output directories can be of interest for the user.

* Files:

1. `all_fam.seq2sp.tsv`: links between sequence names and species (for all families). Can be the input of a next Amalgam run.

2. `families.txt`: all families us in this Amalgam run.

* Directories:

1. `assembly_results_by_fam`: contains several subdirectories, each containing the results for each gene family:

     * a. `MSA_out`: final MSAs (by family)
     * b. `GeneTreeReconciled_out`: final reconciled gene trees (by family)
     * c. `GeneTree_out`: final gene trees before reconciliation (by family)
     * d. `Orthologs_out`: ortholog relationship defined at the reconciliation step (by family)
     * e. `DL_out`: Duplication/Losses events defined at the reconciliation step (by family)
     * f. `FilterSummary_out`: Filtering summary (stats and sequences discarded by the `--mpast` option) (by family)

2. `draft_assemblies`: contains draft assemblies, *i. e.* raw sequences and cds for each target species
3. `assembly_results_only_seq`: contains all sequences reconstructed by Amalgam (concatenated in a single file) and a table with the annotation by family

*Note that in the* `outdir` *directory another subdirectory is created*: `outdir/_files` *(contains links to files in the *`_AmalgamCache`* directory). This is not useful for the user.*

#### 2.2.2.2. How to use Amalgam results?

You've now finished the Amalgam "basic" tutorial. You reconstructed a mouse transcriptome from RNA-Seq data; in addition, these transcripts have been assigned to gene family alignments that you can use directly for comparative phylogenomic analyses. Finally, gene trees integrating your newly assembled transcripts are available for each family.

#### 2.2.2.3. I used Docker to run Amalgam: can I exit the Docker container without losing my results? Where are the results on my local machine?

Don't worry, your results are on your machine too. They will be in the directory specified by the option `--outdir` (which is either the shared directory between your computer and the `Docker` container or one of its subdirectories). The `--outdir` directory does not contain the "real" results but rather links to the `_AmalgamCache` directory (where the "real" results are stored). If you wish to copy the `--outdir` directory, you must first get rid of these links. For example, use `cp -rL /home/crey/shared/outdir/ /home/crey/new/location/for/outdir`.




---------------------------
---------------------------


# 3. Going further with Amalgam: playing around with Amalgam possibilities

The "basic" tutorial above concerns the typical use of Amalgam starting from only RNA-Seq data. However, one can already have an assembly or existing alignments on its local machine. Below are examples of Amalgam usage in these cases. We will use the environment and the data already used in the "basic" tutorial above.

**Of note**: you might already have some files on your computer and you would like to access them from the `Docker` container. These files **must be** in the shared directory (such as `/home/crey/shared/`) or a subdirectory of it. For example, RNA-Seq data would be in  `/home/crey/shared/rna_seq/`, the gene family alignments would be in the directory `/home/crey/shared/gene/family/alignments/`... *If you run Amalgam without using* `Docker`*, this is not necesary.*

(Remind that an Amalgam command line needs at least 4 arguments that specify the input directories or files: `--sample-sheet`, `--species-tree`, `--alignment-dir` and `--seq2sp-dir`.)



### 3.1. I just have a transcriptome assembly and no RNA-Seq data: can I still use Amalgam?

Yes, you can. If you don't have RNA-Seq data or simply don't want to use it, you can add your own transcriptome to multi-sequence alignments.

For demonstration purposes, you can get such a transcriptome [here](data/draft_transcriptomes.fa) (small fasta file) and put it in `$DATA_DIR`.

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/draft_transcriptomes.fa
```

Note that `draft_transcriptomes.fa` sequences must be **CDSs**. UTRs will not be trimmed by Amalgam.

Here is the associated sample sheet to this transcriptome (you might have to adapt this to your data). 

id	|species	|ref_species	|path_fastx_single	|path_fastx_left	|path_fastx_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens	|-	|-	|-	|-	|yes	| /home/crey/shared/data/draft_transcriptomes.fa	|no


You can copy it or get it from [here](data/sample_sheet.only_draft_transcriptome.tsv) and put it in `$DATA_DIR`.

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/sample_sheet.only_draft_transcriptome.tsv
```

The next step is to run Amalgam, and you're done! The Amalgam output will be in `$OUT_DIR/only_draft_transcriptome`.

```
amalgam_app.byte --outdir $OUT_DIR/only_draft_transcriptome --sample-sheet $DATA_DIR/sample_sheet.only_draft_transcriptome.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50 
```

### 3.2. I want to use Amalgam on my RNA-Seq data but I already have a transcriptome: can I use it?

Providing a transcriptome assembly as long as RNA-Seq data will speed up Amalgam (compared to only RNA-Seq data) because the assembly process is included within Amalgam; this assembly step will thus be bypassed. It will also refine your transcriptome with the help of the RNA-Seq data during the assisted assembly step. 


For demonstration purposes, you can get such a transcriptome [here](data/draft_transcriptomes.fa) (small fasta file) and put it in `$DATA_DIR`.

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/draft_transcriptomes.fa
```

*If you want your assmbly file to be readable in the* `Docker` *container, it must be in the shared directory (such as* `/home/crey/shared/`*) or a subdirectory of it.* Note that `draft_transcriptomes.fa` sequences must be **CDSs**. UTRs will not be trimmed by Amalgam.


Here is the associated sample sheet to this transcriptome (you might have to adapt this to your data). 

id	|species	|ref_species	|path_fastx_single	|path_fastx_left	|path_fastx_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens	|-	| /home/crey/shared/data/rna_seq/Mus_musculus_1.fq	|/home/crey/shared/data/rna_seq/Mus_musculus_2.fq	|UP	|yes	| /shared/directory/data/draft_transcriptomes.fa	|yes


You can copy this table or get it from [here](data/sample_sheet.with_draft_transcriptome.tsv) and put it in `$DATA_DIR`.

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/sample_sheet.with_draft_transcriptome.tsv
```

The next step is to run Amalgam, and you're done! The Amalgam output will be in `$OUTT_DIR/with_draft_transcriptomes`.

```
amalgam_app.byte --outdir $OUTT_DIR/with_draft_transcriptomes --sample-sheet $DATA_DIR/sample_sheet.with_draft_transcriptome.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50
```


### 3.3. I do not want to build a whole-transcriptome but just use the assisted assembler for specific families: is it possible?

This is possible; it will bypass the standard assembly process. You still need RNA-Seq data. 

Here is the sample sheet that you must use (note a `no` in the `run_standard` column)

id	|species	|ref_species	|path_fastx_single	|path_fastx_left	|path_fastx_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens	|-	|/home/crey/shared/data/rna_seq/Mus_musculus_1.fq	|/home/crey/shared/data/rna_seq/Mus_musculus_2.fq	|UP	|no	| -	|no


You can copy it or get this table from [here](data/sample_sheet.only_assisted.tsv) and put it in `$DATA_DIR`

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/sample_sheet.only_assisted.tsv
```

The next step is to run Amalgam, and you're done! The Amalgam output will be in `$OUT_DIR/only_assisted`.

```
amalgam_app.byte --outdir $OUT_DIR/only_assisted --sample-sheet $DATA_DIR/sample_sheet.only_assisted.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50
```

### 3.4. In Amalgam documentation, it is said that we can use multiple guide species and RNA-Seq data coming from different species: how to do this?

Here is an example sample sheet that you can use. The `species` column refers to the RNA-Seq data, and the `ref_species` column to the guide species. To use RNA-Seq data from multiple species as input, you must have as many rows as the species number. Guide species can be different for every input species. Each line is independent from the others, so the options `yes` or `no` in the `run_standard`, `path_assembly` and `run_apytram` columns can be combined.


id	|species	|ref_species	|path_fastx_single	|path_fastx_left	|path_fastx_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---
AMM	|Mus_musculus	|Homo_sapiens,Cavia_porcellus	|-	|/home/crey/shared/data/rna_seq/Mus_musculus_1.fq	|/home/crey/shared/data/rna_seq/Mus_musculus_2.fq	|UP	|yes	| -	|yes
ATT|Tursiops_truncatus	|Sus_scrofa	|-	|/home/crey/shared/data/rna_seq/Tursiops_truncatus_1.fq	|/home/crey/shared/data/rna_seq/Tursiops_truncatus_2.fq	|UP	|**no**	| -	|yes




### 3.5. I already have multiple-sequence alignments; I want to use Amalgam tools to refine my alignments but I have neither RNA-Seq data nor transcriptome

You just have to feed Amalgam with an empty sample sheet (only column names) and run Amalgam as usual (remind that your MSAs must be in a directory specified by the option `--alignment-dir`).

id	|species	|ref_species	|path_fastx_single	|path_fastx_left	|path_fastx_right	|orientation	|run_standard	|path_assembly	|run_apytram
---|---|---|---|---|---|---|---|---|---

You can copy it or get it from [here](data/sample_sheet.nornaseq.tsv) and put it in $DATA_DIR

``` R
cd $DATA_DIR
wget https://github.com/CarineRey/amalgam/wiki/data/sample_sheet.nornaseq.tsv
```

You can then run Amalgam:
```
amalgam_app.byte --outdir $OUT_DIR/nornaseq --sample-sheet $DATA_DIR/sample_sheet.nornaseq.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5
```


## TO DO LIST

- [X] Remove configuration in the output_dir

- [X] change `:` to `\t` in the `Sp2Seq_link/` dir

- [X] split raw transcriptome by species

- [X] add sister sequence in the table in the `Sp2Seq_link/` dir

- [ ] replace amalgam.bite by amalgam

- [ ] Explain column 8, 9 and 10 (yes or No) in sample sheet file

- [ ] Ensembl API not working? (It work with me, to test again)



