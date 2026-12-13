-- Tauri 任务：找到 src-tauri/tauri.conf.json 才出现。
-- npm 内置模板只会为每个 script 生成 “npm run xxx”，
-- 没法带参数，所以 “npm run tauri dev” 需要单独一条。

local function find_up(name, dir)
	return vim.fs.find(name, { upward = true, path = dir, type = "file", limit = 1 })[1]
end

local function package_manager(root)
	local lockfiles = {
		{ "pnpm-lock.yaml", "pnpm" },
		{ "yarn.lock", "yarn" },
		{ "bun.lockb", "bun" },
		{ "bun.lock", "bun" },
		{ "package-lock.json", "npm" },
	}
	for _, entry in ipairs(lockfiles) do
		if vim.uv.fs_stat(vim.fs.joinpath(root, entry[1])) then
			return entry[2]
		end
	end
	return "npm"
end

local function has_tauri_script(root)
	local file = io.open(vim.fs.joinpath(root, "package.json"), "r")
	if not file then
		return false
	end
	local text = file:read("*a")
	file:close()
	local ok, data = pcall(vim.json.decode, text)
	return ok and data.scripts and data.scripts.tauri ~= nil
end

return {
	generator = function(opts)
		-- 先找 package.json 确定项目根，再看根目录里有没有 src-tauri/tauri.conf.json。
		-- 不能直接向上找 tauri.conf.json：它在 src-tauri 里，不是 src 的祖先目录。
		local pkg = find_up("package.json", opts.dir)
		if not pkg then
			return
		end
		local root = vim.fs.dirname(pkg)
		if not vim.uv.fs_stat(vim.fs.joinpath(root, "src-tauri", "tauri.conf.json")) then
			return
		end
		local mgr = package_manager(root)
		local base = has_tauri_script(root) and { mgr, "run", "tauri" } or { "npx", "tauri" }

		local function task(name, sub, open_output)
			return {
				name = name,
				desc = table.concat(base, " ") .. " " .. sub .. " in " .. root,
				builder = function()
					local cmd = vim.list_extend({}, base)
					table.insert(cmd, sub)
					return {
						name = name,
						cmd = cmd,
						cwd = root,
						components = { "default", open_output },
					}
				end,
			}
		end

		return {
			-- dev、build 都是长时间输出，一开始就打开底部面板。
			task("Tauri: dev", "dev", { "open_output", direction = "dock", focus = false }),
			task("Tauri: build", "build", { "open_output", direction = "dock", focus = false }),
		}
	end,
}
