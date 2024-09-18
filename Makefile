
CONTAINER_NAME := atb-buildroot
BUILDROOT := buildroot-2024.02.6

TARGETS := \
	atb_rk3568_mpc_r2_mainline_linux_6_1 \
	atb_rk3568_mpc_r2_vendor_linux_6_1 \
	atb_rk3568_smc_r2_mainline_linux_6_1 \
	atb_rk3588_smc_r0_vendor_linux_6_1 \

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
burn_sd_card:
ifneq ($(and $(TARGET),$(BLKDEV)),)
	dd if=output/$(TARGET)/images/sd_emmc_$(TARGET).img of=/dev/$(BLKDEV) bs=1M status=progress; sync
else
	@echo "usage:"
	@printf "    sudo make burn_sd_card TARGET=%s BLKDEV=sdX\n" $(TARGETS)
	@echo ""
	@echo "for example:"
	@echo "    sudo make burn_sd_card TARGET=atb_rk3568_mpc_r2_linux_6_1_92 BLKDEV=sdb"
	@echo ""
	@echo "---------------------------------------------------------------------"
	@echo "List of block devices:"
	@lsblk -o NAME,TRAN,MODEL,SIZE --nodeps -e7
endif

################################################################################
