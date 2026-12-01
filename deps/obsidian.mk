OBS_MAKEFILE := $(lastword $(MAKEFILE_LIST))

OBS_FLATPAK := md.obsidian.Obsidian
OBS_SOCK_LINK := /run/user/$(UID)/.obsidian-cli.sock
OBS_SOCK_TARGET = /run/user/$(UID)/.flatpak/$(OBS_FLATPAK)/xdg-run/.obsidian-cli.sock
OBS_CONFIG_FILE := $(HOME)/.config/obsidian/obsidian.json
OBS_CLI_SRC := $(HOME)/.local/share/flatpak/app/$(OBS_FLATPAK)/current/active/files/obsidian-cli
OBS_CLI := $(HOME)/.local/bin/obsidian


$(OBS_SOCK_LINK): $(OBS_MAKEFILE)
	ln -svf "$(OBS_SOCK_TARGET)" "$@"
	touch -h "$@"
	# $(OBS_SOCK_TARGET) might not exist if obsidian isn't currently running
	if [[ -e "$(OBS_SOCK_TARGET)" ]]; then \
		touch -h "$(OBS_SOCK_TARGET)"; \
	fi


$(OBS_CONFIG_FILE):
	@mkdir -p $(dir $@)
	@test -s "$@" || echo '{}' > "$@"


$(OBS_CLI_SRC): $(PKG)/flatpak.apps.installed


# symlink flatpak-installed CLI into ~/.local/bin
$(OBS_CLI): $(OBS_CLI_SRC) $(OBS_MAKEFILE)
	ln -sfv "$(OBS_CLI_SRC)" "$@"


# enable CLI access in user-level config file
.PHONY: .obsidian-config
.obsidian-config: $(OBS_CONFIG_FILE) $(OBS_MAKEFILE)
	OBS_CONFIG=$$(jq -r < "$(OBS_CONFIG_FILE)"); \
	if [[ $$(jq -r .cli <<< "$$OBS_CONFIG" ) != 'true' ]]; then \
		jq -r '.cli = true' <<< "$$OBS_CONFIG" > "$(OBS_CONFIG_FILE)"; \
	fi


.PHONY: obsidian
obsidian: .obsidian-config $(PKG)/flatpak.apps.installed $(OBS_SOCK_LINK) $(OBS_CLI)
