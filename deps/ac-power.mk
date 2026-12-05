AC_POWER_UDEV_RULE := /etc/udev/rules.d/90-ac-power.rules

.PHONY: ac-power-target
ac-power-target: | .setup
	systemctl --user daemon-reload

$(AC_POWER_UDEV_RULE): assets/90-ac-power.rules | ac-power-target
	sudo $(INSTALL) --mode=0644 $< $@
	sudo udevadm control --reload
	sudo udevadm trigger --action=change --subsystem-match=power_supply --attr-match=type=Mains

.PHONY: ac-power
ac-power: ac-power-target $(AC_POWER_UDEV_RULE)
