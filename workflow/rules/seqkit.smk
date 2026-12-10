rule seqkit:
    input:
        fqs = lambda wc: config["species"][wc.species].get(wc.readset),
    output:
        tsv = "results/read_qc/seqkit/{species}-{readset}.tsv"
    resources:
        runtime=60,
        mem_mb=32000,
        cpus_per_task=24,
    threads:
        24
    log:
        "results/logs/seqkit/{species}-{readset}.log"
    shell:
        """
        seqkit stats -j {threads} -Ta {input.fqs} > {output.tsv}
        """
