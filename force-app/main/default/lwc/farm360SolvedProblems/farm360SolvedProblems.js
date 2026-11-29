/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement, wire } from 'lwc';
import search from '@salesforce/apex/Farm360LibraryController.search';

const CHIPS = ['All', 'Diseases', 'Pests', 'Nutrition'];

export default class Farm360SolvedProblems extends LightningElement {
    draft = '';
    term = '';
    category = 'All';
    results = [];
    selectedId;
    loaded = false;
    showChatHint = false;

    @wire(search, { term: '$term', category: '$category' })
    wired({ data, error }) {
        if (data) {
            this.results = data;
            this.selectedId = data.length ? data[0].id : undefined;
            this.loaded = true;
        } else if (error) {
            this.results = [];
            this.selectedId = undefined;
            this.loaded = true;
        }
    }

    get chips() {
        return CHIPS.map((c) => ({
            label: c,
            pressed: c === this.category ? 'true' : 'false',
            cls: c === this.category ? 'chip chip-on' : 'chip'
        }));
    }

    get cards() {
        return this.results.map((r) => ({
            ...r,
            eyebrow: `${(r.crop || 'Tomato').toUpperCase()} · ${(r.category || '').toUpperCase()}`,
            cls: r.id === this.selectedId ? 'result result-on' : 'result',
            current: r.id === this.selectedId ? 'true' : 'false'
        }));
    }

    get selected() {
        const r = this.results.find((x) => x.id === this.selectedId);
        return r ? { ...r, eyebrow: `${(r.crop || 'Tomato').toUpperCase()} · ${(r.category || '').toUpperCase()}` } : null;
    }

    get hasResults() {
        return this.results.length > 0;
    }

    get countLabel() {
        const n = this.results.length;
        const noun = n === 1 ? 'result' : 'results';
        return this.term ? `${n} ${noun} for “${this.term}”` : `${n} solved ${n === 1 ? 'problem' : 'problems'}`;
    }

    get showEmpty() {
        return this.loaded && !this.hasResults;
    }

    handleInput(event) {
        this.draft = event.target.value;
    }

    handleKey(event) {
        if (event.key === 'Enter') {
            this.runSearch();
        }
    }

    runSearch() {
        this.term = (this.draft || '').trim();
    }

    handleChip(event) {
        this.category = event.currentTarget.dataset.chip;
    }

    handleSelect(event) {
        this.selectedId = event.currentTarget.dataset.id;
        // On phones the detail is below the list: bring it into view.
        const detail = this.template.querySelector('.detail');
        if (detail && window.innerWidth < 768) {
            detail.scrollIntoView({ behavior: 'smooth', block: 'start' });
        }
    }

    // Opens the Farm360 chat (farm360Chat listens for this event on every page).
    handleAsk() {
        const detail = { handled: false };
        try {
            window.dispatchEvent(new CustomEvent('farm360openchat', { detail }));
        } catch (e) {
            detail.handled = false;
        }
        this.showChatHint = !detail.handled;
    }
}