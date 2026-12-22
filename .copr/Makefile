# Called by COPR (method "make srpm") and by ci/build.sh:
# make -f .copr/Makefile srpm outdir=<directory>
name := asus-numberpad-driver
top := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/..)

.PHONY: srpm
srpm:
	rpm -q rpmdevtools rpm-build >/dev/null || dnf -y install rpmdevtools rpm-build
	work=$$(mktemp -d) && \
	cp $(top)/*.rules $(top)/*.service $(wildcard $(top)/*.patch) $$work/ && \
	spectool --get-files --sources --directory $$work $(top)/$(name).spec && \
	cd $$work && sha256sum --check --strict $(top)/sources.sha256 && \
	rpmbuild -bs --define "_sourcedir $$work" --define "_srcrpmdir $(outdir)" $(top)/$(name).spec
