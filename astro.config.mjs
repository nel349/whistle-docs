// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

const softwareJsonLd = JSON.stringify({
	'@context': 'https://schema.org',
	'@type': 'SoftwareApplication',
	name: 'Whistle',
	alternateName: 'Whistle: Agent Remote',
	applicationCategory: 'DeveloperApplication',
	operatingSystem: 'iOS 17+, Android 10+, macOS, Linux, Windows (WSL2)',
	description:
		'Native iOS and Android companion for reading, approving, and steering coding agents (Claude Code, Antigravity CLI, Codex, Gemini, and Grok) running on your own laptop over end-to-end encrypted Tailscale connections.',
	url: 'https://nel349.github.io/whistle-docs/',
	softwareHelp: 'https://nel349.github.io/whistle-docs/agent-guide.md',
	offers: {
		'@type': 'Offer',
		price: '0',
		priceCurrency: 'USD',
	},
});

export default defineConfig({
	site: 'https://nel349.github.io',
	base: '/whistle-docs',
	integrations: [
		starlight({
			title: 'Whistle',
			description: 'Read, approve, and steer the coding agents running on your laptop from iOS and Android — end-to-end encrypted over Tailscale.',
			favicon: '/favicon.svg',
			logo: {
				light: './src/assets/whistle-mark-black.svg',
				dark: './src/assets/whistle-mark-white.svg',
				alt: 'Whistle',
			},
			customCss: ['./src/styles/custom.css'],
			social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/nel349/whistle-docs' }],
			editLink: { baseUrl: 'https://github.com/nel349/whistle-docs/edit/main/' },
			head: [
				{
					tag: 'link',
					attrs: {
						rel: 'apple-touch-icon',
						href: '/whistle-docs/apple-touch-icon.png',
					},
				},
				{
					tag: 'link',
					attrs: {
						rel: 'alternate',
						type: 'text/markdown',
						title: 'Setup guide and runbooks for coding agents',
						href: 'https://nel349.github.io/whistle-docs/agent-guide.md',
					},
				},
				{
					tag: 'link',
					attrs: {
						rel: 'alternate',
						type: 'text/plain',
						title: 'LLMs documentation index',
						href: 'https://nel349.github.io/whistle-docs/llms.txt',
					},
				},
				{
					tag: 'link',
					attrs: {
						rel: 'alternate',
						type: 'text/plain',
						title: 'Complete LLMs documentation corpus',
						href: 'https://nel349.github.io/whistle-docs/llms-full.txt',
					},
				},
				{
					tag: 'meta',
					attrs: {
						property: 'og:type',
						content: 'website',
					},
				},
				{
					tag: 'meta',
					attrs: {
						property: 'og:site_name',
						content: 'Whistle Documentation',
					},
				},
				{
					tag: 'meta',
					attrs: {
						property: 'og:image',
						content: 'https://nel349.github.io/whistle-docs/og-card.png',
					},
				},
				{
					tag: 'meta',
					attrs: {
						name: 'twitter:card',
						content: 'summary_large_image',
					},
				},
				{
					tag: 'meta',
					attrs: {
						name: 'twitter:image',
						content: 'https://nel349.github.io/whistle-docs/og-card.png',
					},
				},
				{
					tag: 'script',
					attrs: { type: 'application/ld+json' },
					content: softwareJsonLd,
				},
				{
					tag: 'script',
					content:
						"try{if(!localStorage.getItem('starlight-theme')){localStorage.setItem('starlight-theme','dark');document.documentElement.dataset.theme='dark';}var p=localStorage.getItem('whistle-docs-palette');if(p){document.documentElement.dataset.palette=p;}}catch(e){}",
				},
			],
			sidebar: [
				{
					label: 'Start here',
					items: [
						{ label: 'What you need', slug: 'start/what-you-need' },
						{ label: 'Install on the laptop', slug: 'start/install' },
						{ label: 'Set up Tailscale', slug: 'guides/tailscale' },
						{ label: 'Pair your phone', slug: 'start/pair' },
					],
				},
				{
					label: 'Guides',
					items: [
						{ label: 'Using Whistle', slug: 'guides/using' },
						{ label: 'Push notifications', slug: 'guides/push-notifications' },
						{ label: 'Let your agent set it up', slug: 'guides/agent-setup' },
						{ label: 'Runbooks for agents', slug: 'guides/runbooks' },
						{ label: 'Add another Herdr session', slug: 'guides/another-session' },
						{ label: 'Messages between your computers', slug: 'guides/messages' },
						{ label: 'Windows (WSL2)', slug: 'guides/windows' },
					],
				},
				{
					label: 'Reference & Help',
					items: [
						{ label: 'Architecture & Protocol', slug: 'reference/architecture' },
						{ label: 'The whistle command', slug: 'help/command' },
						{ label: 'How it works', slug: 'help/how-it-works' },
						{ label: 'Troubleshooting', slug: 'help/troubleshooting' },
						{ label: 'Privacy Policy', slug: 'help/privacy' },
					],
				},
			],
		}),
	],
});
