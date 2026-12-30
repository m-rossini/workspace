.DEFAULT_GOAL := help
SHELL := /bin/bash

REPO ?=
SKILL ?=
MCP ?=
NAME ?=
ARGS ?=

.PHONY: help full-sync sync-interactive \
	repos-check repos-sync repos-sync-ci repo-sync \
	scan scan-check \
	agents-check agents-install agents-upgrade \
	plugins-check plugins-sync \
	skills-sync \
	mcp-distribute mcp-collect mcp-remove \
	fleet-check fleet-sync fleet-install-agents kube-apps \
	checkpoint-take checkpoint-list checkpoint-rename checkpoint-close \
	ports

help: ## Show available commands and variables
	@awk 'BEGIN{FS=":.*?## "} /^##@ /{printf "\n\033[1m%s\033[0m\n", substr($$0, 5)} /^[a-z][a-z-]*:.*?## /{printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@printf "\nVariables:\n"
	@printf "  REPO=<name>    sibling repo for repo-sync\n"
	@printf "  SKILL=<name>   one skill for skills-sync (all if empty)\n"
	@printf "  MCP=<name>     MCP server for mcp-distribute/mcp-remove\n"
	@printf "  NAME=<label>   checkpoint name for checkpoint-rename\n"
	@printf "  ARGS=\"...\"     extra args for scan\n"

##@ Sync

full-sync: ## Full sync: agents, skills, plugins, MCP distribute, repos (non-interactive)
	./ai-sync --non-interactive

sync-interactive: ## Open the interactive sync menu
	./ai-sync

##@ Repositories

repos-check: ## Fetch and report sibling repo status (no pulls)
	./scripts/sync-repos.sh --check

repos-sync: ## Fetch and fast-forward-pull sibling repos (interactive)
	./scripts/sync-repos.sh

repos-sync-ci: ## Fetch and fast-forward-pull sibling repos (non-interactive)
	./scripts/sync-repos.sh --non-interactive

repo-sync: ## Sync one sibling repo (REPO=<name>)
	@test -n "$(REPO)" || { echo "REPO is required (e.g. make repo-sync REPO=bns)"; exit 1; }
	./scripts/sync-repos.sh "$(REPO)"

##@ Projects

scan: ## Find untracked sibling directories (asks to add)
	./scripts/scan-new-projects.sh $(ARGS)

scan-check: ## List untracked sibling directories without asking
	./scripts/scan-new-projects.sh --check

##@ Agents & plugins

agents-check: ## Report installed agent CLIs
	./scripts/install-agents.sh --check

agents-install: ## Install missing agent CLIs
	./scripts/install-agents.sh

agents-upgrade: ## Upgrade installed agent CLIs
	./scripts/install-agents.sh --upgrade

plugins-check: ## Report Ponytail plugin status
	./scripts/sync-plugins.sh --check

plugins-sync: ## Install or refresh the Ponytail plugin
	./scripts/sync-plugins.sh

skills-sync: ## Sync skills (SKILL=<name> for one, empty for all)
	./scripts/sync-skills.sh $(SKILL)

##@ MCP servers

mcp-distribute: ## Distribute MCP servers from hub to agents (MCP=<name> optional)
	./scripts/sync-mcp-distribute.py $(MCP)

mcp-collect: ## Collect MCP servers from agents into the hub
	./scripts/sync-mcp-collect.py

mcp-remove: ## Remove an MCP server everywhere (MCP=<name>)
	@test -n "$(MCP)" || { echo "MCP is required (e.g. make mcp-remove MCP=playwright)"; exit 1; }
	./scripts/sync-mcp-remove.py "$(MCP)"

##@ Fleet

fleet-check: ## Report fleet status without changes
	./scripts/sync-fleet.sh --check

fleet-sync: ## Sync the fleet
	./scripts/sync-fleet.sh

fleet-install-agents: ## Sync the fleet and install missing agents
	./scripts/sync-fleet.sh --install-agents

##@ Kubernetes

kube-apps: ## Show hub-deployed apps, access ports and the cluster pod layout
	./scripts/kube-apps.sh

##@ Session checkpoints

checkpoint-take: ## Collect current agent sessions into .checkpoint
	./checkpoint take

checkpoint-list: ## List saved session checkpoints
	./checkpoint list

checkpoint-rename: ## Rename this session checkpoint (NAME=<label>)
	@test -n "$(NAME)" || { echo "NAME is required (e.g. make checkpoint-rename NAME=work)"; exit 1; }
	./checkpoint rename "$(NAME)"

checkpoint-close: ## Mark this session checkpoint closed
	./checkpoint close

##@ Ports

ports: ## Regenerate ports.mk from ports.yaml
	python3 scripts/gen-ports-mk.py
