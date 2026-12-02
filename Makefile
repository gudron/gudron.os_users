# helpers
mkfile_path := $(abspath $(lastword $(MAKEFILE_LIST)))
current_dir_path := $(dir $(mkfile_path))
current_dir := $(notdir $(patsubst %/,%,$(dir $(mkfile_path))))

.PHONY: clean_roles update_roles clean_collections update_collections

clean_roles:
	@echo "Removing roles"
	@rm -rf roles
	@echo "Done"

update_roles: clean_roles
	@echo "Installing roles"
	@ansible-galaxy install -p roles -r requirements.yml
	@echo "Done"

clean_collections:
	@echo "Removing collections"
	@rm -rf collections/*
	@echo "Done"

update_collections: clean_collections
	@if grep -q '^collections:' requirements.yml; then \
		echo "Installing collections"; \
		ansible-galaxy collection install -p collections -r requirements.yml; \
	else \
		echo "No collections defined in requirements.yml, skipping"; \
	fi
	@echo "Done"
