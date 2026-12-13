-- Maven 任务：自动找最近的 pom.xml，优先用项目自带的 mvnw。
-- 放在 lua/overseer/template/user/ 下，overseer 会自动发现。

local function find_up(name, dir)
	return vim.fs.find(name, { upward = true, path = dir, type = "file", limit = 1 })[1]
end

local function read_file(path)
	local file = io.open(path, "r")
	if not file then
		return ""
	end
	local text = file:read("*a")
	file:close()
	return text or ""
end

return {
	condition = { filetype = { "java", "xml", "kotlin" } },
	-- 用 generator 而不是 builder：只有真的找到 pom.xml 时才出现在任务列表里。
	generator = function(opts)
		local pom = find_up("pom.xml", opts.dir)
		if not pom then
			return
		end
		local dir = vim.fs.dirname(pom)

		-- 有 mvnw 就用它，没有就用系统的 mvn。
		local wrapper = find_up("mvnw", dir)
		local mvn = "mvn"
		if wrapper and vim.fn.executable(wrapper) == 1 then
			mvn = vim.fn.fnamemodify(wrapper, ":p")
		end

		local function task(name, goals)
			return {
				name = name,
				desc = "Run '" .. goals .. "' in " .. dir,
				builder = function()
					return {
						-- 任务列表和完成提示里显示的名字；不写的话会显示整条命令。
						name = name,
						cmd = mvn .. " " .. goals,
						cwd = dir,
						components = {
							"default",
							{ "open_output", direction = "dock", focus = false },
						},
					}
				end,
			}
		end

		local tasks = {
			task("Maven: test", "test"),
			task("Maven: package", "package -DskipTests"),
		}

		-- Spring Boot 项目才有 spring-boot:run。
		if read_file(pom):find("spring%-boot%-maven%-plugin") then
			table.insert(tasks, 1, task("Maven: spring-boot:run", "spring-boot:run"))
		end

		-- 其它 goal 走这个：没有默认值，所以会弹表单让你输入。
		table.insert(tasks, {
			name = "Maven: custom",
			desc = "Run any Maven goals in " .. dir,
			params = {
				goals = {
					type = "string",
					name = "Goals",
					desc = "例如 clean install -DskipTests、-pl core -am test",
					order = 1,
				},
			},
			builder = function(params)
				return {
					name = "Maven: custom",
					cmd = mvn .. " " .. params.goals,
					cwd = dir,
					components = {
						"default",
						-- 任务一开始就打开底部面板，长命令也能看实时输出。
						{ "open_output", direction = "dock", focus = false },
					},
				}
			end,
		})

		return tasks
	end,
}
