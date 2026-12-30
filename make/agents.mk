##@ This computer
.PHONY: doctor sound-install sound-check sound-remove

doctor: ## Show which agents, helpers and sound hooks are set up here
	@"$(PROJECT_ROOT)/harness/doctor.sh"

sound-install: ## Install or update the sound hooks (A=claude|codex, default both)
	@"$(PROJECT_ROOT)/harness/sound/install.sh" install $(A)

sound-check: ## Play both sounds through the installed hooks
	@"$(PROJECT_ROOT)/harness/sound/check.sh"

sound-remove: ## Remove the sound hooks (A=claude|codex, default both)
	@"$(PROJECT_ROOT)/harness/sound/install.sh" remove $(A)

##@ Repositories and runs
.PHONY: scaffold rollout

scaffold: ## Add the shared agent files to a repository, keeping existing files (TARGET=<path>)
	@"$(PROJECT_ROOT)/scaffold/apply.sh" "$(TARGET)"

rollout: ## Summarize the newest agent run (A=claude|codex, or F=<transcript.jsonl>)
	@"$(PROJECT_ROOT)/rollout/summary.sh" $(if $(F),"$(F)",$(A))
