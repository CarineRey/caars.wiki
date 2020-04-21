
PWD=`pwd`

DOCKER_caars := $(if ${DOCKER_caars},${DOCKER_caars},caars)

test_prepdata:
	mkdir -p example/test1
	cd example/test1 && bash ../../src/test_tuto.sh -t prep_data -d ${DOCKER_caars}  -s $(PWD)/../../src/

test_options:
	mkdir -p example/test2
	cd example/test2 && bash ../../src/test_tuto.sh -t options_caars -d ${DOCKER_caars}  -s $(PWD)/../../src/

tests:
	@echo DOCKER_caars: ${DOCKER_caars}
	mkdir -p example/tests
	cd example/tests && bash ../../src/test_tuto.sh -t options_caars_and_prep_data -d ${DOCKER_caars} -s  $(PWD)/../../src/

clean_test1:
	cd example && (rm -r test1/ || exit 0)
clean_test2:
	cd example && (rm -r test2/ || exit 0)
clean_tests:
	cd example && (rm -r tests/ || exit 0)

build_dock:
	cd etc/ && bash build_tuto.sh
push_dock:
	cd etc/ && bash build_tuto.sh push_yes

build_dock_dev:
	cd etc/ && bash build_tuto_dev.sh
push_dock_dev:
	cd etc/ && bash build_tuto_dev.sh push_yes

.PHONY: test1 test2 clean_test1 clean_test2 clean_tests build_dock push_dock build_dock_dev push_dock_dev
