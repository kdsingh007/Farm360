/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement, api } from 'lwc';

export default class Farm360Hero extends LightningElement {
    @api headline = 'Describe your crop problem. Get a plan, not just an answer.';
    @api subline = 'Free for farmers. An expert steps in when needed.';
    @api browseUrl = 'solved-problems';

    showChatHint = false;

    steps = [
        { id: 1, title: 'Describe the problem', text: 'Tell the agent your crop, district and what you see. It asks what it needs.' },
        { id: 2, title: 'Get a plan with a weather check', text: 'Clear steps, timed around the rain forecast for your district.' },
        { id: 3, title: 'Expert review if serious', text: 'Severe or unclear cases go to an agronomist with the full details.' },
        { id: 4, title: 'Your district gets warned', text: 'When many farmers report the same problem, nearby farms get an alert.' }
    ];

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