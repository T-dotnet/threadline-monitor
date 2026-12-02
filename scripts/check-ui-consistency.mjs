import ts from "typescript";
import { readdirSync, readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const read = (path) => readFileSync(resolve(root, path), "utf8");
const files = (folder, suffix) => readdirSync(resolve(root, folder)).filter((file) => file.endsWith(suffix)).sort().map((file) => `${folder}/${file}`);
const parse = (path) => ts.createSourceFile(path, read(path), ts.ScriptTarget.Latest, true, ts.ScriptKind.TSX);
const stories = files("src/stories", ".stories.tsx");
const documented = new Set();
for (const path of stories) {
  const source = parse(path);
  source.forEachChild((node) => {
    if (!ts.isImportDeclaration(node) || !node.moduleSpecifier.text.includes("/ui/")) return;
    const bindings = node.importClause?.namedBindings;
    if (bindings && ts.isNamedImports(bindings)) for (const element of bindings.elements) documented.add((element.propertyName ?? element.name).text);
  });
}

const components = [];
for (const path of files("src/ui", ".tsx")) {
  parse(path).forEachChild((node) => {
    if (!node.modifiers?.some((modifier) => modifier.kind === ts.SyntaxKind.ExportKeyword)) return;
    if (ts.isFunctionDeclaration(node) && /^[A-Z]/.test(node.name?.text ?? "")) components.push({ name: node.name.text, path });
    if (ts.isVariableStatement(node)) for (const declaration of node.declarationList.declarations) {
      if (ts.isIdentifier(declaration.name) && /^[A-Z]/.test(declaration.name.text)) components.push({ name: declaration.name.text, path });
    }
  });
}

const findings = components.filter((component) => !documented.has(component.name)).map((component) => ({ file: component.path, rule: "story-coverage", message: `${component.name} needs a Storybook example.` }));
const pages = [];
const passive = new Set(["div", "section", "article", "details", "form", "li", "ol", "ul"]);
function classStrings(node) {
  if (ts.isStringLiteral(node) || ts.isNoSubstitutionTemplateLiteral(node)) return [node.text];
  if (ts.isTemplateExpression(node)) return [node.head.text, ...node.templateSpans.map((span) => span.literal.text), ...node.templateSpans.flatMap((span) => classStrings(span.expression))];
  const values = [];
  ts.forEachChild(node, (child) => { values.push(...classStrings(child)); });
  return values;
}

for (const path of files("src/app", ".tsx")) {
  const source = parse(path);
  const masters = new Set();
  source.forEachChild((node) => {
    if (!ts.isImportDeclaration(node)) return;
    if (node.moduleSpecifier.text.endsWith("/ui/card")) findings.push({ file: path, rule: "master-surface", message: "Import Section directly instead of compatibility Card aliases." });
    if (node.moduleSpecifier.text.includes("/ui/")) {
      const bindings = node.importClause?.namedBindings;
      if (bindings && ts.isNamedImports(bindings)) for (const element of bindings.elements) masters.add(element.name.text);
    }
  });
  let uses = 0;
  function visit(node, owner = "") {
    if (ts.isFunctionDeclaration(node)) owner = node.name?.text ?? owner;
    if (ts.isJsxOpeningElement(node) || ts.isJsxSelfClosingElement(node)) {
      const tag = node.tagName.getText(source);
      const line = source.getLineAndCharacterOfPosition(node.getStart(source)).line + 1;
      if (masters.has(tag)) uses++;
      if (["select", "textarea"].includes(tag)) findings.push({ file: path, line, rule: "master-field", message: `Use the shared ${tag === "select" ? "Select" : "Textarea"} component.` });
      if (tag === "input") {
        const type = node.attributes.properties.find((attribute) => ts.isJsxAttribute(attribute) && attribute.name.getText(source) === "type")?.initializer;
        const value = type && ts.isStringLiteral(type) ? type.text : "text";
        if (!["file", "hidden", "range", "color"].includes(value)) findings.push({ file: path, line, rule: "master-field", message: "Use the shared Input, Checkbox or Radio component." });
      }
      const classes = node.attributes.properties.find((attribute) => ts.isJsxAttribute(attribute) && attribute.name.getText(source) === "className")?.initializer;
      if (classes && !["EmailPreview", "SmsPreview"].includes(owner)) {
        for (const value of classStrings(classes)) {
          // Account popovers are transient controls, not page content panels.
          if (value.includes("shadow-dropdown")) continue;
          const box = /(?:^|\s)rounded(?:-\S+)?(?:\s|$)/.test(value) && /(?:^|\s)border(?:\s|$)/.test(value) && /border-(?:divider|primary)/.test(value);
          if (box && passive.has(tag)) findings.push({ file: path, line, rule: "divider-surface", message: `${tag} uses an enclosed content panel. Use Section, Disclosure or divider rows.` });
          if (tag === "Section" && /(?:^|\s)border-primary\//.test(value)) findings.push({ file: path, line, rule: "divider-colour", message: "Section boundaries must use the shared divider token." });
          if (tag === "button" && /rounded-feature|shadow-(?:sm|md)/.test(value)) findings.push({ file: path, line, rule: "divider-action", message: "Content navigation must use divider rows rather than raised cards." });
        }
      }
    }
    ts.forEachChild(node, (child) => visit(child, owner));
  }
  visit(source);
  pages.push({ file: path, masterComponents: [...masters].sort(), masterUses: uses });
}

const unique = [...new Map(findings.map((finding) => [JSON.stringify(finding), finding])).values()];
const result = { componentCount: components.length, documentedCount: components.filter((component) => documented.has(component.name)).length, storyFiles: stories.length, pageModules: pages.length, findings: unique, pages };
if (process.argv.includes("--json")) console.log(JSON.stringify(result, null, 2));
else {
  console.log(`UI consistency: ${result.documentedCount}/${result.componentCount} master components documented; ${result.pageModules} application modules scanned.`);
  for (const finding of unique) console.error(`${finding.file}${finding.line ? `:${finding.line}` : ""} [${finding.rule}] ${finding.message}`);
  if (!unique.length) console.log("PASS: shared field components, divider surfaces, divider colour and Storybook coverage.");
}
process.exitCode = unique.length ? 1 : 0;
