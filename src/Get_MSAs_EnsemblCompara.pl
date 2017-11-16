use strict;
use warnings;

use Bio::EnsEMBL::Registry;
use Bio::AlignIO;
use Bio::EnsEMBL::Compara::DBSQL::DBAdaptor;

use List::MoreUtils qw(any uniq);

use Getopt::Long;

my $species_string   = "";
my $ref_species_string   = "";
my $guide_species_string   = "";
my $family_string    = "";
my $output    = "output";

#GetOptions ("length=i" => \$length,    # numeric
#            "file=s"   => \$data,      # string
#            "verbose"  => \$verbose)   # flag
#or die("Error in command line arguments\n");

GetOptions ("s=s"   => \$species_string,
            "r=s"   => \$ref_species_string,
            "g=s"   => \$guide_species_string,
            "f=s"   => \$family_string,
            "o=s"  =>  \$output)
or die("Error in command line arguments\n");


my @species_subset = split(",", $species_string);
my $species_number =  @species_subset ;
print "Species(".$species_number."):\n";
print "\t- ".join("\n\t- ", @species_subset )."\n";

if ($species_number == 0 ) {
    die("Error in command line arguments. No species (-s).\n")
}

my @guide_species_subset = split(",", $guide_species_string);
my $guide_species_number =  @guide_species_subset ;
print "Guide species(".$guide_species_number."):\n";
print "\t- ".join("\n\t- ", @guide_species_subset )."\n";

if ($guide_species_number == 0 ) {
    die("Error in command line arguments. No guide species (-g).\n")
}

foreach my $guide (@guide_species_subset) {
    if (not ( any {$_ eq $guide} @species_subset)){
         die("Error in command line arguments.".$guide." is not in the species subset.\n")
    }
}


my @ref_species_subset = split(",", $ref_species_string);
my $ref_species_number =  @ref_species_subset ;

if (not $ref_species_number == 0) {
    print "Ref Species(".$ref_species_number."):\n";
    print "\t- ".join("\n\t- ", @ref_species_subset )."\n";
}

my @family_subset = split(",", $family_string);
my $family_number =  @family_subset ;
print "Family (".$family_number."):\n";
print "\t- ".join("\n\t- ", @family_subset )."\n";

if ($family_number == 0 ) {
    die("Error in command line arguments. No family (-f).\n")
}


my $error;
mkdir $output or $error = $!;
unless (-d $output) {
    die "Cannot create directory '$output': $error";
}

foreach my $dir (("MSA","Seq2SpTable","MSA_ref","Seq2SpTable_ref")) {
    mkdir $output."/".$dir or $error = $!;
    unless (-d $output."/".$dir) {
    die "Cannot create directory '$output."/".$dir': $error";
}
}

my $all_tree = 0;
if ($family_string eq  "all") {
    $all_tree = 1;
}

my $taxonomy_level = "";

my $registry = 'Bio::EnsEMBL::Registry';
$registry->load_registry_from_db(
    -host => 'ensembldb.ensembl.org', # alternatively 'useastdb.ensembl.org'
    -user => 'anonymous'
);

my $tree_adaptor = Bio::EnsEMBL::Registry->get_adaptor('Multi','compara','GeneTree');

# Write or not results
my $write_output_by_family = 1;


my $trees = [];
my $tree = "";
if ($all_tree) {
   print "Get all Ensembl gene trees\n";
   $trees = $tree_adaptor->fetch_all();
}
else
{   
    print "Get adaptator for ".$family_number." Ensembl gene trees\n";
    foreach my $tree_name (@family_subset) {
        print "\t -".$tree_name."\n";
        $tree = $tree_adaptor->fetch_by_stable_id($tree_name);
        push ($trees, $tree);
    }
}
  
# Test log file
my $filename_list = $output."/list_families.tsv";
open(my $fh_list, '>', $filename_list) or die "Could not open file '$filename_list' $!";
print $fh_list "GeneTree_Id\t#All_Seqs\t#".$taxonomy_level."_Seqs\t#nb_sp\t#nb_guide_sp\t#nb_ref_sp\tStatus\n";
close $fh_list;

print "Parse:\n";


foreach my $tree (@{$trees}) {
    if (not (defined $tree)) {
        next;
    }
    
    my $name = $tree->stable_id;
    my $member_type = $tree->member_type;
    
    if ( length $name) {
        print "\t- ", $name, " ";
        print $tree->tree_type," ", $tree->member_type, " \n";
        }
        
    if ( length $name && $member_type eq "protein" ) {
        my $root = $tree->root;
        my $alignment = $root->get_AlignedMemberSet;
        #my @all_members = @{$alignment->get_all_Members};
        
        #only get ensembl sources
        my @all_members = @{$alignment->get_Member_by_source("ENSEMBLPEP")};
        
        my $sq_number = $#all_members + 1;
        if ( $sq_number > 0 ) {
            if ( $write_output_by_family ) {
                my $filtered_alignment = Bio::EnsEMBL::Compara::AlignedMemberSet->new();
                my $ref_filtered_alignment = Bio::EnsEMBL::Compara::AlignedMemberSet->new();
                
                my @seq2sp_content;                
                my @filtered_species;
                
                my @ref_seq2sp_content;                
                my @ref_filtered_species;
                
                my $guide_species = 0;
                foreach my $member (@all_members) {
                    my $species = $member->taxon->scientific_name;
                    $species =~s/ /_/g ;
                    if ( any {$_ eq $species} @species_subset) {
                        push(@seq2sp_content, $member->stable_id."\t".$species);
                        $filtered_alignment->add_Member($member);
                        push(@filtered_species, $species);
                        if ( any {$_ eq $species} @guide_species_subset) {
                            $guide_species += 1;
                        }
                    }
                    
                    if ( any {$_ eq $species} @ref_species_subset) {
                        push(@ref_seq2sp_content, $member->stable_id."\t".$species);
                        $ref_filtered_alignment->add_Member($member);
                        push(@ref_filtered_species, $species)
                    }
                 }    
                 
                 my @all_f_members = @{$filtered_alignment->get_all_Members};
                 my $sq_f_number = $#all_f_members + 1;
                 my @uniq_species = uniq(@filtered_species);
                 my $sp_number = $#uniq_species + 1;                
                 my @ref_uniq_species = uniq(@ref_filtered_species);
                 my $ref_sp_number = $#ref_uniq_species + 1;                
                 
                 my $status = "D";
                if ( $sq_f_number > 0 && $sp_number > 2 && $guide_species >= 1) {
                    $status = "K";
                    my $filename_seq2sp = $output."/Seq2SpTable/".$name.".tsv";
                    open(my $fh_seq2sp, '>', $filename_seq2sp) or die "Could not open file '$filename_seq2sp' $!";
                    print $fh_seq2sp join("\n", @seq2sp_content)."\n";
                    close $fh_seq2sp; 


                    my $filename_cds2 = $output."/MSA/".$name.".fa";
                    open(my $fh_cds2, '>', $filename_cds2) or die "Could not open file '$filename_cds2' $!";
                    $filtered_alignment->print_alignment_to_file(
                                $fh_cds2,
                                -interleaved => 0,
                                -format      => "fasta",
                                -idlength    => 60,
                                -seq_type => 'cds',
                                -flat_displayname => 1,
                                -REMOVE_GAPS => 1);
                    close $fh_cds2;
                }
                if ($ref_sp_number > 0) { 
                        my $filename_seq2sp_ref= $output."/Seq2SpTable_ref/".$name.".tsv";
                        open(my $fh_seq2sp_ref, '>', $filename_seq2sp_ref) or die "Could not open file '$filename_seq2sp_ref' $!";
                        print $fh_seq2sp_ref join("\n", @ref_seq2sp_content)."\n";
                        close $fh_seq2sp_ref; 
                        
                        my $filename_cds2_ref = $output."/MSA_ref/".$name.".fa";
                        open(my $fh_cds2_ref, '>', $filename_cds2_ref) or die "Could not open file '$filename_cds2_ref' $!";
                        $ref_filtered_alignment->print_alignment_to_file(
                                $fh_cds2_ref,
                                -interleaved => 0,
                                -format      => "fasta",
                                -idlength    => 60,
                                -seq_type => 'cds',
                                -flat_displayname => 1,
                                -REMOVE_GAPS => 1);
                        close $fh_cds2_ref;
                }
                
                open(my $fh_list, '>>', $filename_list) or die "Could not open file '$filename_list' $!";
                print $fh_list join(";", map { $tree->$_ }  qw(stable_id)),"\t", $sq_number,"\t", $sq_f_number, "\t", $sp_number, "\t", $guide_species, "\t", $ref_sp_number, "\t", $status, "\n";
                close $fh_list;


            }
        }
    }
    
    $tree->release_tree;
}
