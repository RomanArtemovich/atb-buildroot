
CONTAINER_NAME := atb-buildroot
BUILDROOT := buildroot-2025.02.6

# RK3568 MPC
TARGETS += atb_rk3568_mpc_r2_mainline_linux_6_1
TARGETS += atb_rk3568_mpc_r2_vendor_linux_6_1
TARGETS += atb_rk3568_mpc_r2_vendor_linux_5_10
TARGETS += atb_rk3568_mpc_r2_vendor_linux_5_10_190_alt
TARGETS += atb_rk3568_mpc_panel_vendor_linux_6_1

# RK3568 SMC
TARGETS += atb_rk3568_smc_r2_mainline_linux_6_1
TARGETS += atb_rk3568_smc_r2_vendor_linux_6_1

TARGETS += atb_rk3568_smc_r3_mainline_linux_6_1
TARGETS += atb_rk3568_smc_r3_vendor_linux_6_1

# RK3588 SMC
TARGETS += atb_rk3588_smc_r0_vendor_linux_6_1
TARGETS += atb_rk3588_smc_r1_vendor_linux_6_1
TARGETS += atb_rk3588_smc_r1_vendor_linux_5_10_190_alt

# COMMON TARGETS
TARGETS += atb_arm64_mainline_linux_6_16

################################################################################
# default make goal
all:
	@echo "usage:"
	@printf "    make %s\n" $(TARGETS)
	@echo ""
	@echo "    make burn_sd_card"


.PHONY: $(TARGETS) \
		docker_drop_build_cache

################################################################################
$(TARGETS):
	tar -xf $(BUILDROOT).tar.gz
	mkdir -p output/$@

	docker build \
		--build-arg UID=$(shell id -u) \
		--build-arg GID=$(shell id -g) \
		--tag $(CONTAINER_NAME) .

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
burn_sd_card:
	@sudo python3 ./scripts/burn_sd_card.py $(TARGETS)

################################################################################
