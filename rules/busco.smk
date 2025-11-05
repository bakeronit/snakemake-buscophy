rule busco_download:
    output:
        sets="results/busco/lineages/{lineage}/info/species.info"
    params:
        dwnld="results/busco"
    log:
        "results/logs/busco/download_{lineage}.log"
    #conda:
    #    "../envs/busco_6.yml"
    container:
        "docker://ezlabgva/busco:v6.0.0_cv1"
    shell:
        """
        ( [ -d {params.dwnld} ] || mkdir -p {params.dwnld} )
        busco --download_path {params.dwnld} --download {wildcards.lineage} &> {log}
        """

rule busco_run:
    input:
        assembly=os.path.join(input_dir , "{species}.fas"),
        sets="results/busco/lineages/{lineage}/info/species.info"
    params:
        mode="genome",
        busco_out_dir="results/busco/{species}",
        lineages_dir="results/busco/lineages",
        busco_args=busco_args,
        gene_predictor = "--metaeuk" if not "augustus" in busco_args else ""
    output:
        busco_summary="results/busco/{species}/short_summary.specific.{lineage}.{species}.json",
        busco_summary_txt="results/busco/{species}/short_summary.specific.{lineage}.{species}.txt",
        busco_table="results/busco/{species}/run_{lineage}/full_table.tsv"
    threads:
        config["max_threads"]
    log:
        "results/logs/busco/{species}.{lineage}.busco.log"
    benchmark:
        "results/benchmark/busco/{species}.{lineage}.txt"
    #conda:
    #    "../envs/busco_6.yml"
    container:
        "docker://ezlabgva/busco:v6.0.0_cv1"
    shell:
        """
        if [[ "{params.gene_predictor}" = "--metaeuk" ]]; then
            echo "Using metaeuk as gene predictor"
        elif [[ "{workflow.deployment_settings.deployment_method}" = "apptainer" || "{workflow.deployment_settings.deployment_method}" = "singularity" ]]; then
            echo "Using Augustus as gene predictor, copying config files to tmp/config"
            mkdir -p ./tmp
            cp -r /usr/local/config ./tmp/config
            export AUGUSTUS_CONFIG_PATH=tmp/config
        fi

        busco --mode {params.mode} \
        --in {input.assembly} \
        --out {params.busco_out_dir} \
        {params.busco_args} {params.gene_predictor} \
        --quiet \
        --lineage_dataset {params.lineages_dir}/{wildcards.lineage} \
        --cpu {threads} \
        --force --offline | tee -a {log}

        rm -rf ./tmp
        """

rule busco_summary:
    input:
        expand("results/busco/{species}/short_summary.specific.{lineage}.{species}.json", 
            lineage=busco_lineages, 
            species=FILES.species 
            )
    output:
        "results/busco/summary/busco_figure.png"
    params:
        dir="results/busco/summary/"
    threads: 1
    #conda:
    #    "../envs/busco_6.yml"
    container:
        "docker://ezlabgva/busco:v6.0.0_cv1"
    shell:
        """
        for file in {input}; do cp $file {params.dir}; done
        busco --plot {params.dir}
        """