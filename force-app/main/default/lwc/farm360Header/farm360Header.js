/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement } from 'lwc';
import basePath from '@salesforce/community/basePath';

const PAGES = [
    { key: 'home', label: 'Home', path: '/' },
    { key: 'solved', label: 'Solved problems', path: '/solved-problems' },
    { key: 'about', label: 'About & privacy', path: '/about-privacy' }
];

export default class Farm360Header extends LightningElement {
    menuOpen = false;

    get homeUrl() {
        return `${basePath}/`;
    }

    get links() {
        const here = (window.location.pathname || '/').replace(/\/+$/, '');
        return PAGES.map((p) => {
            const href = p.path === '/' ? `${basePath}/` : `${basePath}${p.path}`;
            const current = p.path === '/' ? here === basePath || here === '' : here.endsWith(p.path);
            return {
                ...p,
                href,
                ariaCurrent: current ? 'page' : null,
                cls: current ? 'link link-current' : 'link'
            };
        });
    }

    get menuLabel() {
        return this.menuOpen ? 'Close menu' : 'Open menu';
    }

    get menuExpanded() {
        return this.menuOpen ? 'true' : 'false';
    }

    toggleMenu() {
        this.menuOpen = !this.menuOpen;
    }
}