# helpers
mkfile_path := $(abspath $(lastword $(MAKEFILE_LIST)))
current_dir_path := $(dir $(mkfile_path))
current_dir := $(notdir $(patsubst %/,%,$(dir $(mkfile_path))))

.PHONY: clean_collections update_collections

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
