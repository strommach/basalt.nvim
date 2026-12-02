// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

// https://astro.build/config
export default defineConfig({
	integrations: [
		starlight({
			title: 'Basalt',
			description:
				'A lightweight, minimal Neovim 0.12+ distribution built around native features, lazy loading on top of vim.pack, and a < 30 ms startup budget.',
			logo: {
				src: './src/assets/basalt-logo.svg',
				alt: 'Basalt logo',
			},
			favicon: '/favicon.svg',
			customCss: ['./src/styles/custom.css'],
			social: [
				{
					icon: 'github',
					label: 'GitHub',
					href: 'https://github.com/strommach/basalt.nvim',
				},
			],
			editLink: {
				baseUrl: 'https://github.com/strommach/basalt.nvim/edit/main/docs/',
			},
			sidebar: [
				{
					label: 'Getting Started',
					items: [
						{ label: 'Installation', slug: 'getting-started/installation' },
						{ label: 'Philosophy & Architecture', slug: 'getting-started/philosophy' },
						{ label: 'Configuration', slug: 'getting-started/configuration' },
					],
				},
				{
					label: 'Core Modules & Plugins',
					items: [
						{ label: 'Default Stack Overview', slug: 'core/overview' },
						{ label: 'LSP (nvim-lspconfig)', slug: 'core/lsp' },
						{ label: 'Completion (Native)', slug: 'core/completion' },
						{ label: 'Treesitter', slug: 'core/treesitter' },
						{ label: 'Fuzzy Finder (fzf-lua)', slug: 'core/picker' },
						{ label: 'File Explorer (oil.nvim)', slug: 'core/explorer' },
						{ label: 'Basalt Colorscheme', slug: 'core/theme' },
					],
				},
				{
					label: 'Opt-in Extras',
					items: [
						{ label: 'How Extras Work', slug: 'extras/overview' },
						{ label: 'Tool Extras', slug: 'extras/tools' },
						{ label: 'Language Extras', slug: 'extras/languages' },
					],
				},
				{
					label: 'Cookbooks',
					items: [
						{ label: 'Adding & Overriding Plugins', slug: 'cookbooks/plugins' },
						{ label: 'Adding & Configuring LSPs', slug: 'cookbooks/lsp' },
						{ label: 'Adding Treesitter Parsers', slug: 'cookbooks/treesitter' },
						{ label: 'Custom Keymaps & Autocmds', slug: 'cookbooks/keymaps-and-autocmds' },
						{ label: 'Profiling & Performance', slug: 'cookbooks/performance' },
					],
				},
				{
					label: 'Migration',
					items: [
						{ label: 'Migrating from LazyVim', slug: 'guides/migrating-from-lazyvim' },
					],
				},
				{
					label: 'Reference',
					items: [
						{ label: 'Keymaps', slug: 'reference/keymaps' },
						{ label: 'Commands', slug: 'reference/commands' },
						{ label: 'Options & Defaults', slug: 'reference/options' },
						{ label: 'Plugin Spec (basalt.pack)', slug: 'reference/pack-spec' },
					],
				},
			],
		}),
	],
});
