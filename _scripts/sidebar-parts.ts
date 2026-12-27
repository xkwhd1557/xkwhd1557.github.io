// 렌더링 직전에 sidebar-parts.txt를 읽어 _quarto.yml의 과목 사이드바를 부-장-절로 맞춘다.
// 실제로 있는 장 폴더(index.qmd가 있는 폴더)만 넣고, 바뀐 것이 있을 때만 파일을 쓴다.
const read = (p: string) => Deno.readTextFileSync(p);
const exists = (p: string) => { try { return Deno.statSync(p).isFile; } catch { return false; } };

function main() {
  if (!exists("sidebar-parts.txt")) return;
  const courses = new Map<string, [string, string[]][]>();
  let cur: [string, string[]][] | undefined;
  for (const raw of read("sidebar-parts.txt").split(/\r?\n/)) {
    const line = raw.trim();
    if (!line || line.startsWith("#")) continue;
    const head = line.match(/^\[(.+)\]$/);
    if (head) { cur = []; courses.set(head[1], cur); continue; }
    const eq = line.lastIndexOf("=");
    if (eq < 0 || !cur) { console.warn(`[sidebar-parts] 알 수 없는 줄: ${line}`); continue; }
    cur.push([line.slice(0, eq).trim(), line.slice(eq + 1).trim().split(/\s+/).filter(Boolean)]);
  }

  const original = read("_quarto.yml");
  const eol = original.includes("\r\n") ? "\r\n" : "\n";
  const lines = original.split(/\r?\n/);
  for (const [course, parts] of courses) {
    const start = lines.indexOf(`    - id: "${course.replaceAll("/", "-")}"`);
    if (start < 0) { console.warn(`[sidebar-parts] 사이드바 없음: ${course}`); continue; }
    let end = start + 1;
    while (end < lines.length && !/^ {4}- id: /.test(lines[end]) && !/^\S/.test(lines[end])) end++;
    while (lines[end - 1].trim() === "") end--;
    const title = lines.slice(start, end).find((l) => l.startsWith("      title: ")) ?? `      title: "${course}"`;
    const block = [lines[start], title, '      style: "docked"', "      collapse-level: 2", "      search: true",
      "      contents:", `        - href: ${course}/index.qmd`, "          contents:"];
    const listed = new Set<string>();
    for (const [name, chapters] of parts) {
      block.push(`            - section: "${name}"`);
      chapters.forEach((c) => listed.add(c));
      const found = chapters.filter((c) => exists(`${course}/${c}/index.qmd`));
      if (found.length) block.push("              contents:");
      for (const c of found) {
        block.push(`                - href: ${course}/${c}/index.qmd`, `                  contents: "${course}/${c}/**"`);
      }
    }
    for (const d of Deno.readDirSync(course)) {
      if (d.isDirectory && /^\d\d-/.test(d.name) && !listed.has(d.name)) {
        console.warn(`[sidebar-parts] ${course}/${d.name}: sidebar-parts.txt에 없어서 사이드바에 안 나옵니다.`);
      }
    }
    lines.splice(start, end - start, ...block);
  }
  const updated = lines.join(eol);
  if (updated !== original) {
    Deno.writeTextFileSync("_quarto.yml", updated);
    console.log("[sidebar-parts] _quarto.yml 사이드바를 갱신했습니다.");
  }
}
main();
