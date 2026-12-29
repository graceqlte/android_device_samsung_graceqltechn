# Without SEANDROIDENFORCE at the end Samsung's bootloader shows a warning at every start
$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(recovery_ramdisk) $(recovery_kernel) $(TARGET_PREBUILT_DTB)
	@echo -e ${PRT_IMG}"----- Making recovery image ------"${CL_RST}
	$(call build-recoveryimage-target, $@)
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	@echo -e ${PRT_IMG}"----- Made recovery image: $@ --------"${CL_RST}
	@echo -e ${PRT_IMG}"----- Packing recovery image for Odin ------"${CL_RST}
	$(hide) cd $(PRODUCT_OUT) && tar -H ustar --owner=0 --group=0 --numeric-owner -cf recovery.tar recovery.img
	$(hide) cd $(PRODUCT_OUT) && md5sum -t recovery.tar >> recovery.tar && mv recovery.tar recovery.tar.md5
	@echo -e ${PRT_IMG}"----- Packed recovery image for Odin: $(PRODUCT_OUT)/recovery.tar.md5 --------"${CL_RST}
