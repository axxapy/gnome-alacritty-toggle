.PHONY: gettext dist help schemas
.DEFAULT_GOAL=help
uuid:=$(shell jq -r .uuid metadata.json)

help:  ## Show this help
	@awk 'BEGIN {FS = ":.*?## "} /^[\/a-zA-Z_-]+:.*?## / {sub("\\\\n",sprintf("\n%22c"," "), $$2);printf "\033[36m%-25s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

dist: ## Prepare zip file for extensions.gnome.org
	gnome-extensions pack --force --extra-source LICENSE --extra-source README.md .
	# Older pack versions include compiled schemas. Newer ones omit them (zip exit 12: nothing to do).
	zip -d $(uuid).shell-extension.zip schemas/gschemas.compiled || test $$? -eq 12

schemas: ## Compile glib schemas
	glib-compile-schemas ./schemas/

test-wayland:
	dbus-run-session -- gnome-shell --nested --wayland
