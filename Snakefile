#### SNAKEFILE ####

import pandas as pd 
import os
from os import listdir 
from os.path import isfile, join
import numpy as np

configfile: "config.yaml"

input_dir=config["input_dir"]
busco_lineages=config["lineage"]
busco_args=config["busco_args"]
workflow_folder = os.path.dirname(os.path.abspath(workflow.snakefile))

sys.path.append(os.path.join(workflow_folder, "scripts"))

print('workflow directory can be found here: {}'.format(workflow_folder))

FILES=glob_wildcards(os.path.join(input_dir , "{species}.{ext, (fa|fas)}"))

FILES=glob_wildcards(os.path.join(input_dir , "{species}.fas"))


localrules: all

rule all:
    input:
        "results/busco/summary/busco_figure.png"
        #"results/busco/summary/busco_figure.png",
        #"results/phylo/busco_phylo.treefile",
        #"results/phylo/busco_phylo_nt.treefile"

### I would suggest adding a rule here to convert all assemblies into upper-case letters. This will remove issues downstream with nt/aa differences


include: "rules/busco.smk"
include: "rules/phylo.smk"


onsuccess:
    print("Workflow finished successfully!\nThank you for using buscophy.")
#    print("Generating report...")
#    shell("snakemake --report report.zip")
    print("Done!")

onerror:
    print("An error occurred!")
    print("See the log file for more details ...")
