##@ Checks
.PHONY: ci shell-lint test

ci: ## Run every check at the same time
	@$(MAKE) --no-print-directory --jobs --output-sync=target shell-lint test

shell-lint: ## Check the shell scripts with ShellCheck
	@find harness scaffold rollout scripts tests -name '*.sh' -print0 | \
		xargs -0 shellcheck -x -P SCRIPTDIR -S warning

test: ## Test the sound hook and installer with a stub player, in a scratch home
	@"$(PROJECT_ROOT)/tests/sound.sh"
