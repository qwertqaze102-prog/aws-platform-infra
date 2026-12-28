.PHONY: fmt validate lint scan

ROOTS := bootstrap envs/dev envs/prod

fmt:
	terraform fmt -check -recursive

validate:
	@for dir in $(ROOTS); do \
		echo "=== validate $$dir ==="; \
		(cd $$dir && terraform init -backend=false -input=false && terraform validate) || exit 1; \
	done

lint:
	@for dir in $(ROOTS); do \
		echo "=== tflint $$dir ==="; \
		(cd $$dir && tflint --recursive) || exit 1; \
	done

scan:
	docker run --rm -v "$(PWD):/src:ro" aquasec/trivy:latest config --severity HIGH,CRITICAL /src
