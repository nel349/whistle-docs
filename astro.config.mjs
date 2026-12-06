// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
	site: 'https://nel349.github.io',
	base: '/whistle-docs',
	integrations: [
		starlight({
			title: 'Whistle',
			description: 'Read and answer the coding agents on your laptop from your iPhone.',
			social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/nel349/whistle-docs' }],
			editLink: { baseUrl: 'https://github.com/nel349/whistle-docs/edit/main/' },
			// Agents reading any page find their own guide in the page head.
			head: [{ tag: 'link', attrs: { rel: 'alternate', type: 'text/markdown', title: 'Setup guide for coding agents', href: 'https://nel349.github.io/whistle-docs/agent-guide.md' } }],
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
						{ label: 'Add another Herdr session', slug: 'guides/another-session' },
						{ label: 'Let your agent set it up', slug: 'guides/agent-setup' },
						{ label: 'Runbooks for agents', slug: 'guides/runbooks' },
						{ label: 'Messages between your computers', slug: 'guides/messages' },
						{ label: 'Using Whistle', slug: 'guides/using' },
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
