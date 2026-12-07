local M = {}

function M:peek(job)
	local limit = job.area.h
	local child, err = Command("bat")
		:arg({
			"--color=always",
			"--style=numbers",
			"--paging=never",
			"--wrap=character",
			"--terminal-width", tostring(job.area.w),
		})
		:arg(tostring(job.file.path))
		:stdout(Command.PIPED)
		:stderr(Command.NULL)
		:spawn()

	if not child then
		return ya.preview_widget(job, ui.Text.parse("bat: " .. err):area(job.area))
	end

	-- job.skip is now in visual rows (bat already wrapped), so skip exactly that many output lines
	local i = 0
	while i < job.skip do
		local _, event = child:read_line()
		if event ~= 0 then break end
		i = i + 1
	end

	local lines = {}
	repeat
		local line, event = child:read_line()
		if event ~= 0 then break end
		lines[#lines + 1] = line
	until #lines >= limit

	child:start_kill()
	if job.skip > 0 and #lines < limit then
		ya.emit("peek", { math.max(0, job.skip + #lines - limit), only_if = job.file.url, upper_bound = true })
	else
		local s = table.concat(lines, ""):gsub("\t", string.rep(" ", rt.preview.tab_size))
		ya.preview_widget(job, ui.Text.parse(s):area(job.area):wrap(ui.Wrap.NO))
	end
end

function M:seek(job) require("code"):seek(job) end

return M
