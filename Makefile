
CONTAINER_NAME := atb-buildroot
BUILDROOT := buildroot-2024.02

################################################################################
# default make goal
all:
	@echo "basic commands:"
	@echo "    make atb_rk3568_mpc_r2_linux_6_1_92"
	@echo "    make atb_rk3568_smc_r2_linux_6_1_92"
	@echo ""
	@echo "auxiliary commands:"
	@echo "    make docker_drop_build_cache"


.PHONY: atb_rk3568_mpc_r2_linux_6_1_92 \
		atb_rk3568_smc_r2_linux_6_1_92 \
		docker_drop_build_cache

################################################################################
atb_rk3568_mpc_r2_linux_6_1_92:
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
atb_rk3568_smc_r2_linux_6_1_92:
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
