run-campus:
	cd docker && ./run_campus_experiment.sh /data2/campus/10_14_hathor.bag /data2/campus/10_14_thoth.bag

stop:
	tmux kill-session -t covins