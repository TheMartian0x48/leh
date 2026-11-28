ODIN   ?= odin
LIB    := vendor/odin-imgui/imgui_darwin_arm64.a
COLLECTIONS := -collection:deps=vendor -collection:leh=.
FLAGS  := -thread-count:1 $(COLLECTIONS)

.DEFAULT_GOAL := help
.PHONY: help build run clean lib

help: ## Show this help
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-11s %s\n", $$1, $$2}'

lib: $(LIB) ## Fetch/build third-party deps into vendor/

$(LIB):
	./scripts/setup_vendor.sh

build: $(LIB) ## Build the component demo
	$(call build_app,example,example/demo_app)

define build_app
	$(ODIN) build $(1) -out:$(2) $(FLAGS)
endef

run: $(LIB) ## Build and run the component demo
	$(call build_app,example,example/demo_app)
	./example/demo_app

clean: ## Remove the built app binaries
	rm -f example/demo_app
