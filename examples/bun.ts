export {};

// Example: read icon candidates from Bun.
// Build the CLI first: blood build mobiconkit_cli.main --release -o ./mobiconkit
const binary = process.env.MOBICONKIT ?? "./mobiconkit";
const project = process.argv[2] ?? ".";

const process_ = Bun.spawn([binary, "all", project], { stdout: "pipe", stderr: "inherit" });
const report = (await new Response(process_.stdout).json()) as {
  android: (string | { background: unknown; foreground: unknown })[];
  ios: string[];
};
console.log("android candidates:", report.android.length);
console.log("ios candidates:", report.ios.length);
console.log(report.ios[0] ?? "no iOS icon found");
