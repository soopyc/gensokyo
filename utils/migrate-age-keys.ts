#!/usr/bin/env deno
import { exists } from "jsr:@std/fs@1.0.24/exists";
import * as age from "jsr:@age/age-encryption@0.3.1";
import colors from "npm:yoctocolors@2.2.0";

async function run(prog: string, args: string[], input?: string) {
	const cmd = new Deno.Command(prog, {
		args,
		stdin: input ? "piped" : "inherit",
	});
	const child = cmd.spawn();

	if (input) {
		const encoder = new TextEncoder();
		const writer = child.stdin.getWriter();
		await writer.write(encoder.encode(input));
		await writer.close();
	}
	return await child.status;
}

async function main() {
	if (Deno.args.length != 2) {
		throw new Error("exactly two (2) arguments expected: host, isImpermanent");
	}

	const system = Deno.args[0];
	const impermanent = Deno.args[1].toLowerCase().startsWith("t");
	const localFile = `../creds/sops/.keys/${system}`;
	const destDir = impermanent ? "/persist/private/a-k" : "/var/lib/private/a-k";

	if (await exists(localFile))
		console.warn(
			colors.yellow(
				`WARNING: ${system} already has a key. This will be overwritten when the change is successful.`,
			),
		);

	const identity = await age.generateHybridIdentity();
	const recipient = await age.identityToRecipient(identity);
	console.log(colors.gray(`generated new age key set with recipient: ${recipient.slice(0, 16)}...`));

	console.log(colors.gray(`contacting host ${system}`));
	const result = await run("ssh", ['-t', system, '--',
		`sudo bash -xc 'install -vdm500 "${destDir}" && install -vm400 /dev/null "${destDir}/xw.p" && ` +
		`cat - > "${destDir}/xw.p"`,
		"'"
	], identity);
	if (!result.success) {
		console.error(colors.red("error occurred, not writing key."))
		return 1;
	}

	console.log(colors.green("successfully delivered key."))
	console.log(colors.gray("writing recipient..."))
	await Deno.writeTextFile(localFile, recipient);

	return 0;
}

Deno.exitCode = await main();
