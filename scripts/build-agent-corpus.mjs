#!/usr/bin/env node
// Generates public/llms-full.txt from the canonical docs and agent runbooks so AI coding
// agents and crawlers always have one authoritative, up-to-date Markdown corpus.
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const docsDir = path.join(root, 'src', 'content', 'docs');
const publicDir = path.join(root, 'public');

function stripFrontmatter(raw) {
	const m = raw.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n?/);
	if (!m) return { title: null, description: null, body: raw.trim() };
	const fm = m[1];
	const title = fm.match(/^title:\s*(.+)$/m)?.[1]?.replace(/^['"]|['"]$/g, '').trim() ?? null;
	const description = fm.match(/^description:\s*(.+)$/m)?.[1]?.replace(/^['"]|['"]$/g, '').trim() ?? null;
	const body = raw
		.slice(m[0].length)
		.replace(/^import\s+.*$/gm, '')
		.replace(/<div[^>]*>|<\/div>/g, '')
		.replace(/<CardGrid>|<\/CardGrid>/g, '')
		.replace(/<Card\s+title="([^"]+)"[^>]*>/g, '### $1\n')
		.replace(/<\/Card>/g, '')
		.trim();
	return { title, description, body };
}

const sections = [
	{ label: 'Agent Guide', file: path.join(publicDir, 'agent-guide.md'), url: 'https://nel349.github.io/whistle-docs/agent-guide.md' },
	{ label: 'What you need', file: path.join(docsDir, 'start', 'what-you-need.md'), url: 'https://nel349.github.io/whistle-docs/start/what-you-need/' },
	{ label: 'Install on the laptop', file: path.join(docsDir, 'start', 'install.mdx'), url: 'https://nel349.github.io/whistle-docs/start/install/' },
	{ label: 'Set up Tailscale', file: path.join(docsDir, 'guides', 'tailscale.md'), url: 'https://nel349.github.io/whistle-docs/guides/tailscale/' },
	{ label: 'Pair your phone', file: path.join(docsDir, 'start', 'pair.md'), url: 'https://nel349.github.io/whistle-docs/start/pair/' },
	{ label: 'Using Whistle', file: path.join(docsDir, 'guides', 'using.md'), url: 'https://nel349.github.io/whistle-docs/guides/using/' },
	{ label: 'Push notifications', file: path.join(docsDir, 'guides', 'push-notifications.md'), url: 'https://nel349.github.io/whistle-docs/guides/push-notifications/' },
	{ label: 'Let your agent set it up', file: path.join(docsDir, 'guides', 'agent-setup.md'), url: 'https://nel349.github.io/whistle-docs/guides/agent-setup/' },
	{ label: 'Add another Herdr session', file: path.join(docsDir, 'guides', 'another-session.md'), url: 'https://nel349.github.io/whistle-docs/guides/another-session/' },
	{ label: 'Messages between your computers', file: path.join(docsDir, 'guides', 'messages.md'), url: 'https://nel349.github.io/whistle-docs/guides/messages/' },
	{ label: 'Windows (WSL2)', file: path.join(docsDir, 'guides', 'windows.md'), url: 'https://nel349.github.io/whistle-docs/guides/windows/' },
	{ label: 'Architecture & Protocol Reference', file: path.join(docsDir, 'reference', 'architecture.md'), url: 'https://nel349.github.io/whistle-docs/reference/architecture/' },
	{ label: 'How it works', file: path.join(docsDir, 'help', 'how-it-works.md'), url: 'https://nel349.github.io/whistle-docs/help/how-it-works/' },
	{ label: 'The whistle command', file: path.join(docsDir, 'help', 'command.md'), url: 'https://nel349.github.io/whistle-docs/help/command/' },
	{ label: 'Troubleshooting', file: path.join(docsDir, 'help', 'troubleshooting.md'), url: 'https://nel349.github.io/whistle-docs/help/troubleshooting/' },
	{ label: 'Privacy Policy', file: path.join(docsDir, 'help', 'privacy.md'), url: 'https://nel349.github.io/whistle-docs/help/privacy/' },
	{ label: 'Runbook: setup-laptop', file: path.join(publicDir, 'runbooks', 'setup-laptop.md'), url: 'https://nel349.github.io/whistle-docs/runbooks/setup-laptop.md' },
	{ label: 'Runbook: tailscale', file: path.join(publicDir, 'runbooks', 'tailscale.md'), url: 'https://nel349.github.io/whistle-docs/runbooks/tailscale.md' },
	{ label: 'Runbook: pair-phone', file: path.join(publicDir, 'runbooks', 'pair-phone.md'), url: 'https://nel349.github.io/whistle-docs/runbooks/pair-phone.md' },
	{ label: 'Runbook: another-session', file: path.join(publicDir, 'runbooks', 'another-session.md'), url: 'https://nel349.github.io/whistle-docs/runbooks/another-session.md' },
	{ label: 'Runbook: push-notifications', file: path.join(publicDir, 'runbooks', 'push-notifications.md'), url: 'https://nel349.github.io/whistle-docs/runbooks/push-notifications.md' },
	{ label: 'Runbook: messages-between-computers', file: path.join(publicDir, 'runbooks', 'messages-between-computers.md'), url: 'https://nel349.github.io/whistle-docs/runbooks/messages-between-computers.md' },
	{ label: 'Runbook: phone-cannot-reach-laptop', file: path.join(publicDir, 'runbooks', 'phone-cannot-reach-laptop.md'), url: 'https://nel349.github.io/whistle-docs/runbooks/phone-cannot-reach-laptop.md' },
];

const out = [
	'# Whistle — Complete Documentation & Agent Runbook Corpus',
	'',
	'> Whistle is a native iOS and Android app for reading, approving, and steering coding agents (Claude Code, Antigravity CLI, Codex, Gemini CLI, and Grok running in Herdr) on your own macOS, Linux, or Windows (WSL2) computer over an end-to-end encrypted Tailscale connection — with zero cloud accounts, zero cloud transcript servers, a living Tailscale mesh, Slide-to-Approve Decision Stack, inline @CLI sub-sessions, mid-flight Send Now, pinned last-10 edited-files Diff | File viewer, on-device voice dictation, Lock Screen Live Activities & Android ongoing live status, and optional stateless APNs/FCM push notifications.',
	'',
	'- Website: https://nel349.github.io/whistle-docs/',
	'- Agent entry point: https://nel349.github.io/whistle-docs/agent-guide.md',
	'- Short index: https://nel349.github.io/whistle-docs/llms.txt',
	'- One-line laptop installer: `curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh`',
	'- Open-source relay (AGPL-3.0): https://github.com/nel349/herdr-mobile-relay',
	'- Herdr terminal multiplexer (Apache-2.0): https://herdr.dev',
	'',
];

for (const sec of sections) {
	const raw = fs.readFileSync(sec.file, 'utf8');
	const { title, description, body } = stripFrontmatter(raw);
	out.push('---', '');
	out.push(`## ${title || sec.label}`);
	out.push(`Source: ${sec.url}`);
	if (description) out.push(`Summary: ${description}`);
	out.push('', body, '');
}

const dest = path.join(publicDir, 'llms-full.txt');
fs.writeFileSync(dest, out.join('\n'), 'utf8');
console.log(`Generated ${path.relative(root, dest)} (${sections.length} sections, ${Buffer.byteLength(out.join('\n'))} bytes)`);
