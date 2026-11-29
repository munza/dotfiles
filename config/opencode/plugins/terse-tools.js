// OpenCode plugin: replace verbose built-in tool descriptions with Pi-sized ones (V6: all enabled tools).
// Uses the `tool.definition` hook (OpenCode 1.19.6), which receives { toolID } and a mutable
// { description, parameters, jsonSchema } for every tool before it is sent to the model.
const DESCRIPTIONS = {
  bash: [
    "Run a shell command (zsh) in the working directory and return its output.",
    "Use it for git, tests, builds, and searching or listing files (rg, find, ls).",
    "Optional timeout in ms (default 120000) and workdir. Output over 2000 lines or 50KB is truncated;",
    "the full output is saved to a file you can read.",
  ].join(" "),
  read: [
    "Read a file, or list a directory. Lines are returned as `N: text`, up to 2000 lines from offset",
    "(1-indexed); use offset/limit for large files. Also reads images and PDFs.",
  ].join(" "),
  apply_patch: [
    "Edit files by applying a patch:",
    "*** Begin Patch",
    "*** Add File: <path>        (every following line starts with +)",
    "*** Delete File: <path>",
    "*** Update File: <path>     (optionally followed by *** Move to: <new path>)",
    "@@ <optional line that locates the hunk, e.g. a def>",
    " <unchanged context line, prefixed with a space>",
    "-<removed line>",
    "+<added line>",
    "*** End Patch",
    "One patch may contain several file sections. Give enough context lines to locate each change.",
  ].join("\n"),
  task: [
    "Delegate a self-contained job to a subagent with a fresh context; it returns one final message",
    "(not shown to the user, so summarise it). Use for broad searches or independent parallel work, not for",
    "reading a known file. Say whether it should change code or only research, and what to return.",
    "Pass task_id to continue an earlier subagent session.",
  ].join(" "),
  todowrite: [
    "Maintain a task list for multi-step work (3+ steps or several user requests); skip it for simple tasks.",
    "Statuses: pending, in_progress (exactly one at a time), completed, cancelled. Send the full updated list",
    "each call; mark items completed only after the work and its verification are done.",
  ].join(" "),
  webfetch: "Fetch a URL (http upgraded to https) and return its content as markdown (default), text or html. Read-only.",
  websearch: "Search the web and return result titles, URLs and snippets. Use for current or external information.",
  skill: "Load a skill listed in the system prompt by name; it returns that skill's instructions and file references.",
}

export const TerseTools = async () => ({
  "tool.definition": async ({ toolID }, def) => {
    if (DESCRIPTIONS[toolID]) def.description = DESCRIPTIONS[toolID]
  },
})
