TEST?=ahb_smoke_test
SEED?=1
.PHONY:vcs regression clean
vcs:
	TEST=$(TEST) SEED=$(SEED) bash scripts/run_vcs.sh
regression:
	bash scripts/regression.sh
clean:
	rm -rf build logs coverage csrc simv.daidir ucli.key vc_hdrs.h

