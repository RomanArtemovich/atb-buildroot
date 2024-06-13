
CONTAINER_NAME := atb-buildroot
BUILDROOT := buildroot-2024.02

TARGETS := \
	atb_rk3568_mpc_r2_linux_6_1_92 \
	atb_rk3568_smc_r2_linux_6_1_92 \

################################################################################
# default make goal
all:
	@echo "basic commands:"
	@printf "    make %s\n" $(TARGETS)
	@echo ""
	@echo "auxiliary commands:"
	@echo "    make docker_drop_build_cache"


.PHONY: $(TARGETS) \
		docker_drop_build_cache

################################################################################
$(TARGETS):
	tar -xf $(BUILDROOT).tar.gz
	mkdir -p output/$@

	docker build --tag $(CONTAINER_NAME) .
	docker run --interactive --tty \
		--hostname $(CONTAINER_NAME) \
		--workdir /build/output \
		--volume ./atb_tree:/build/atb_tree \
		--volume ./$(BUILDROOT):/build/buildroot:ro \
		--volume ./buildroot_dl:/build/buildroot_dl \
		--volume ./output/$@:/build/output \
		--env BR2_DL_DIR=/build/buildroot_dl \
		$(CONTAINER_NAME) \
		bash -c "make BR2_EXTERNAL=/build/atb_tree O=/build/output -C /build/buildroot $@_defconfig && bash"

################################################################################

docker_drop_build_cache:
	docker builder prune -a -f

################################################################################
