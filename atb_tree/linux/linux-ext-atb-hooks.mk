# Register extension
LINUX_EXTENSIONS += atb_hooks

# Internal helper: run list of scripts if not empty
define ATB_HOOKS_RUN_SCRIPTS
	@set -e; \
	for _sc in $(1); do \
		if [ -n "$${_sc}" ]; then \
			echo "[ATB] Running $${_sc}"; \
			sh -e $${_sc} $(@D) $(LINUX_DIR) $(LINUX_ARCH_PATH) || exit $$?; \
		fi; \
	done
endef

# PREPARE_KERNEL hook (after extract, before patches)
define ATB_HOOKS_PREPARE_KERNEL
	$(call ATB_HOOKS_RUN_SCRIPTS,$(call qstrip,$(BR2_LINUX_KERNEL_EXT_ATB_PREPARE_SCRIPTS)))
endef
LINUX_PRE_PATCH_HOOKS += ATB_HOOKS_PREPARE_KERNEL

# POST_PATCH hook
define ATB_HOOKS_POST_PATCH
	$(call ATB_HOOKS_RUN_SCRIPTS,$(call qstrip,$(BR2_LINUX_KERNEL_EXT_ATB_POST_PATCH_SCRIPTS)))
endef
LINUX_POST_PATCH_HOOKS += ATB_HOOKS_POST_PATCH

# Pre build hook (generic hook executed by package infra before building linux)
define ATB_HOOKS_PRE_BUILD
	$(call ATB_HOOKS_RUN_SCRIPTS,$(call qstrip,$(BR2_LINUX_KERNEL_EXT_ATB_PRE_BUILD_SCRIPTS)))
endef
LINUX_PRE_BUILD_HOOKS += ATB_HOOKS_PRE_BUILD

# Note: there is no generic LINUX_POST_BUILD_HOOKS in linux.mk; use POST_PATCH if needed.

# Provide a no-op dependency target to satisfy linux.mk '...-patch' dependency
.PHONY: atb_hooks-patch
atb_hooks-patch:
	@true
