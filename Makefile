
CONTAINER_NAME := atb-buildroot
BUILDROOT := buildroot-2024.02

################################################################################
# default make goal
all:
	@echo "usage:"
	@echo "make atb_rk3568_mpc_r2_linux_6_1"
	@echo "make atb_rk3568_smc_r2_linux_6_1"


.PHONY: atb_rk3568_mpc_r2_linux_6_1 \
		atb_rk3568_smc_r2_linux_6_1

################################################################################
atb_rk3568_mpc_r2_linux_6_1:
	tar -xf $(BUILDROOT).tar.gz
	mkdir -p output/$@

	docker build --tag $(CONTAINER_NAME) .
	docker run --interactive --tty \
		--workdir /build/output \
		--volume ./atb_tree:/build/atb_tree:ro \
		--volume ./$(BUILDROOT):/build/buildroot:ro \
		--volume ./output/$@:/build/output \
		$(CONTAINER_NAME) \
		bash -c "make BR2_EXTERNAL=/build/atb_tree O=/build/output -C /build/buildroot $@_defconfig && bash"

################################################################################
atb_rk3568_smc_r2_linux_6_1:
	tar -xf $(BUILDROOT).tar.gz
	mkdir -p output/$@

	docker build --tag $(CONTAINER_NAME) .
	docker run --interactive --tty \
		--workdir /build/output \
		--volume ./atb_tree:/build/atb_tree:ro \
		--volume ./$(BUILDROOT):/build/buildroot:ro \
		--volume ./output/$@:/build/output \
		$(CONTAINER_NAME) \
		bash -c "make BR2_EXTERNAL=/build/atb_tree O=/build/output -C /build/buildroot $@_defconfig && bash"
