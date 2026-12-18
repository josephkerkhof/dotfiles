import {execFileSync} from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import type {ExtensionAPI} from "@earendil-works/pi-coding-agent";

const HOME = os.homedir();
const MEMORY_ROOT = path.join(HOME, ".local/share/agent-memory/projects");
const CLAUDE_PROJECTS = path.join(HOME, ".claude/projects");
const INDEX_LIMIT = 25000;

function gitRoot(cwd: string): string | null {
  try {
    const top = execFileSync("git", ["-C", cwd, "rev-parse", "--show-toplevel"], {
      encoding: "utf8",
      stdio: ["ignore", "pipe", "ignore"],
    }).trim();
    return top ? fs.realpathSync(top) : null;
  } catch {
    return null;
  }
}

function canonicalRoot(root: string): string {
  const dotGit = path.join(root, ".git");
  try {
    if (!fs.lstatSync(dotGit).isFile()) return root;
    const match = /^gitdir:\s*(.+)$/m.exec(fs.readFileSync(dotGit, "utf8"));
    if (!match) return root;
    const gitDir = path.resolve(root, match[1].trim());
    const commonDirFile = path.join(gitDir, "commondir");
    if (!fs.existsSync(commonDirFile)) return root;
    const common = fs.realpathSync(path.resolve(gitDir, fs.readFileSync(commonDirFile, "utf8").trim()));
    return path.dirname(common);
  } catch {
    return root;
  }
}

function projectRoot(cwd: string): string {
  const root = gitRoot(cwd);
  if (root !== null) return canonicalRoot(root);
  try {
    return fs.realpathSync(cwd);
  } catch {
    return path.resolve(cwd);
  }
}

function slugFor(root: string): string {
  return root.replace(/[^a-zA-Z0-9]/g, "-");
}

function pathsFor(cwd: string): {shared: string; claude: string} {
  const slug = slugFor(projectRoot(cwd));
  return {
    shared: path.join(MEMORY_ROOT, slug, "memory"),
    claude: path.join(CLAUDE_PROJECTS, slug, "memory"),
  };
}

function moveLeftovers(from: string, to: string): void {
  for (const entry of fs.readdirSync(from, {withFileTypes: true})) {
    const src = path.join(from, entry.name);
    const dst = path.join(to, entry.name);
    if (!fs.existsSync(dst)) fs.renameSync(src, dst);
  }
}

function ensureMemoryDir(cwd: string): string {
  const {shared, claude} = pathsFor(cwd);
  const hasClaude = fs.existsSync(path.join(HOME, ".claude"));
  let claudeStat: fs.Stats | null = null;
  if (hasClaude) {
    try {
      claudeStat = fs.lstatSync(claude);
    } catch {
      claudeStat = null;
    }
  }

  if (claudeStat?.isDirectory() && !claudeStat.isSymbolicLink()) {
    fs.mkdirSync(path.dirname(shared), {recursive: true});
    if (!fs.existsSync(shared)) {
      fs.renameSync(claude, shared);
      fs.symlinkSync(shared, claude, "dir");
      return shared;
    }
    moveLeftovers(claude, shared);
    if (fs.readdirSync(claude).length === 0) {
      fs.rmdirSync(claude);
      fs.symlinkSync(shared, claude, "dir");
    }
    return shared;
  }

  fs.mkdirSync(shared, {recursive: true});
  if (hasClaude && claudeStat === null) {
    fs.mkdirSync(path.dirname(claude), {recursive: true});
    fs.symlinkSync(shared, claude, "dir");
  }
  return shared;
}

function memorySection(dir: string): string {
  let index = "";
  try {
    index = fs.readFileSync(path.join(dir, "MEMORY.md"), "utf8").slice(0, INDEX_LIMIT);
  } catch {
    index = "";
  }

  return [
    `Memory directory: \`${dir}\``,
    "",
    index ? `MEMORY.md index:\n\n${index}` : "There is no MEMORY.md index in this directory yet.",
    "",
    "Use the read, write, and edit tools to read and update these files.",
    "Add or update a memory when you learn a durable fact for future sessions: a user preference, a correction, a project decision, or a reference. Do not store temporary task details.",
    "Use one file for each fact. Start the file name with `feedback_`, `project_`, `reference_`, or `user_`. Keep this frontmatter:",
    "",
    "```markdown",
    "---",
    "name: short-kebab-name",
    "description: \"one-line summary\"",
    "metadata:",
    "  node_type: memory",
    "  type: feedback",
    "---",
    "```",
    "",
    "Set `type` to `user`, `feedback`, `project`, or `reference`. Update an existing file when the fact changes. Add one line to `MEMORY.md` for each new file, in the same style as the existing lines. Use `[[memory-name]]` links to relate memories.",
    "Claude Code uses the same directory and files. Follow the existing format and do not move files.",
  ].join("\n");
}

export default function (pi: ExtensionAPI) {
  pi.on("before_agent_start", async (event) => {
    const cwd = event.systemPromptOptions.cwd ?? process.cwd();
    let dir: string;
    try {
      dir = ensureMemoryDir(cwd);
    } catch (error) {
      console.error(`agent-memory: could not prepare memory directory: ${String(error)}`);
      dir = pathsFor(cwd).shared;
    }
    event.systemPromptOptions.sections["agent-memory"] = memorySection(dir);
  });
}
