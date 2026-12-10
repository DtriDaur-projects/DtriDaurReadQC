rule longreadsum:
    input:
        fqs = lambda wc: config["species"][wc.species].get(wc.readset),
    output:
        tmpfq = temp("results/read_qc/longreadsum/{species}-{readset}.fq"),
        odir = directory("results/read_qc/longreadsum/{species}-{readset}")
    resources:
        runtime=60,
        mem_mb=32000,
        cpus_per_task=24,
    threads:
        24
    log:
        "results/logs/longreadsum/{species}-{readset}.log"
    shell:
        """
        files=({input.fqs})

        baseline_is_gz=0
        [[ "${{files[0]}}" == *.gz ]] && baseline_is_gz=1

        for f in "${{files[@]}}"; do
            current_is_gz=0
            [[ "$f" == *.gz ]] && current_is_gz=1
            
            if (( current_is_gz != baseline_is_gz )); then
                echo "not all fqs are compressed/uncompressed" >&2
                exit 1
            fi
        done

        if [[ baseline_is_gz == 1 ]]; then
            zcat {input.fqs} > {output.tmpfq}
        else
            cat {input.fqs} > {output.tmpfq}
        fi
        
        longreadsum fq -i {output.tmpfq} -o {output.odir} -t {threads} -g {log}
        """