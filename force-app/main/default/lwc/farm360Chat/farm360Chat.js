/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement } from 'lwc';
import sendMessage from '@salesforce/apex/Farm360ChatController.sendMessage';
import saveSummary from '@salesforce/apex/Farm360ChatController.saveSummary';

// The conversation lives only in memory: a page reload starts a fresh chat.
// Once a case number appears, a summary is saved to that case (server checks case number + phone).
const WELCOME = 'Namaste! Which crop has a problem, and what do you see?';
const OPEN_EVENT = 'farm360openchat';

let nextId = 1;

export default class Farm360Chat extends LightningElement {
    isOpen = false;
    sending = false;
    draft = '';
    sessionId;
    messages = [];

    connectedCallback() {
        this.messages = [this.makeMessage('agent', WELCOME)];
        this.openListener = (event) => {
            if (event && event.detail) {
                event.detail.handled = true;
            }
            this.open();
        };
        window.addEventListener(OPEN_EVENT, this.openListener);
    }

    disconnectedCallback() {
        window.removeEventListener(OPEN_EVENT, this.openListener);
    }

    renderedCallback() {
        if (this.isOpen && this.scrollPending) {
            this.scrollPending = false;
            const list = this.template.querySelector('.messages');
            if (list) {
                list.scrollTop = list.scrollHeight;
            }
        }
        if (this.isOpen && this.focusPending) {
            this.focusPending = false;
            const input = this.template.querySelector('.input');
            if (input) {
                input.focus();
            }
        }
    }

    get viewMessages() {
        return this.messages.map((m) => ({
            ...m,
            rowClass: m.role === 'user' ? 'row row-user' : 'row row-agent',
            bubbleClass: `bubble bubble-${m.role === 'user' ? 'user' : m.kind}`,
            isSuccess: m.kind === 'success',
            isWarn: m.kind === 'warn'
        }));
    }

    get expanded() {
        return this.isOpen ? 'true' : 'false';
    }

    get sendDisabled() {
        return this.sending || !(this.draft && this.draft.trim());
    }

    open() {
        this.isOpen = true;
        this.scrollPending = true;
        this.focusPending = true;
    }

    close() {
        this.isOpen = false;
        const fab = this.template.querySelector('.fab');
        if (fab) {
            fab.focus();
        }
    }

    handleKeydown(event) {
        if (event.key === 'Escape') {
            this.close();
        }
    }

    handleInput(event) {
        this.draft = event.target.value;
    }

    handleInputKey(event) {
        if (event.key === 'Enter' && !event.shiftKey) {
            event.preventDefault();
            this.send();
        }
    }

    async send() {
        const text = (this.draft || '').trim();
        if (!text || this.sending) {
            return;
        }
        this.draft = '';
        const input = this.template.querySelector('.input');
        if (input) {
            input.value = '';
        }
        this.messages = [...this.messages, this.makeMessage('user', text)];
        this.sending = true;
        this.scrollPending = true;
        try {
            const res = await sendMessage({ message: text, sessionId: this.sessionId });
            if (res && res.sessionId) {
                this.sessionId = res.sessionId;
            }
            this.messages = [...this.messages, this.makeMessage('agent', (res && res.reply) || 'Sorry, Farm360 cannot reply right now.')];
        } catch (e) {
            this.messages = [...this.messages, this.makeMessage('agent', 'Sorry, Farm360 cannot reply right now. Please try again in a minute.')];
        } finally {
            this.sending = false;
            this.scrollPending = true;
            this.focusPending = true;
            this.saveSummaryIfCase();
        }
    }

    // Fire-and-forget: the farmer never waits on this, and failures are silent.
    saveSummaryIfCase() {
        if (!this.messages.some((m) => /\b\d{8}\b/.test(m.text || ''))) {
            return;
        }
        const transcript = this.messages.map((m) => ({ role: m.role, text: m.text }));
        saveSummary({ transcriptJson: JSON.stringify(transcript) }).catch(() => {});
    }

    makeMessage(role, text) {
        return { id: `m${nextId++}`, role, text, kind: role === 'agent' ? this.kindOf(text) : 'user' };
    }

    // Highlight the two moments from the design: case created (green) and sent to an agronomist (yellow).
    kindOf(text) {
        const t = (text || '').toLowerCase();
        const hasCase = /\b\d{8}\b/.test(t);
        if (hasCase && /agronomist|escalat/.test(t) && /(now with|sent|review|escalat)/.test(t)) {
            return 'warn';
        }
        if (hasCase && /(case number is|created|registered|recorded)/.test(t)) {
            return 'success';
        }
        return 'agent';
    }

}