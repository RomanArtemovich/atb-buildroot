ATB_PANEL_SIMPLE_DSI_SITE = $(BR2_EXTERNAL_ATB_TREE_PATH)/package/atb_panel_simple_dsi/src
ATB_PANEL_SIMPLE_DSI_SITE_METHOD = local

$(eval $(kernel-module))
$(eval $(generic-package))
