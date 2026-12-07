// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
	site: 'https://nel349.github.io',
	base: '/whistle-docs',
	integrations: [
		starlight({
			title: 'Whistle',
			description: 'Read and answer the coding agents running on your laptop, from your iPhone.',
			favicon: '/favicon.svg',
			logo: {
				src: './src/assets/whistle-icon.svg',
				alt: 'Whistle',
			},
			customCss: ['./src/styles/custom.css'],
			social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/nel349/whistle-docs' }],
			editLink: { baseUrl: 'https://github.com/nel349/whistle-docs/edit/main/' },
			// Agents reading any page discover both the agent runbook guide and llms.txt from <head>.
			head: [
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
					label: 'Help',
					items: [
						{ label: 'Troubleshooting', slug: 'help/troubleshooting' },
						{ label: 'How it works', slug: 'help/how-it-works' },
						{ label: 'The whistle command', slug: 'help/command' },
						{ label: 'Privacy Policy', slug: 'help/privacy' },
					],
				},
			],
		}),
	],
});
