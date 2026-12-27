.DEFAULT_GOAL := help
.PHONY: help setup run lint test package clean

CARGO_MANIFEST := --manifest-path src-tauri/Cargo.toml

help: ## 列出可用命令
	@awk -F ':.*## ' '/^[a-z]+:.*## / { printf "make %-9s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

setup: ## 按锁文件安装前端依赖
	npm ci

run: ## 启动开发版（独立的 App ID 和数据目录）
	npm run tauri -- dev --config src-tauri/tauri.dev.conf.json

lint: ## 检查格式、类型和 Clippy，不改文件
	npm run format:check
	npm exec -- tsc --noEmit
	cargo fmt $(CARGO_MANIFEST) --check
	cargo clippy --all-targets --locked $(CARGO_MANIFEST) -- -D warnings

test: ## 运行前端和 Rust 测试
	npm test
	cargo test --locked $(CARGO_MANIFEST)

package: ## 构建 macOS 发布版，安装包放进 dist/（不含测试）
	bash scripts/package.sh

clean: ## 删除构建产物（.build/、dist/）
	bash scripts/unregister-built-apps.sh
	rm -rf .build dist
