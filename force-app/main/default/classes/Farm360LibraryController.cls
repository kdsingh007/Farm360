/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * "Solved problems" page: searches published crop Knowledge articles for the public site.
 * without sharing: site guests have no Knowledge sharing/channel access of their own. Safe because it returns
 * only Online (published) article content - never Case, Contact or farmer data.
 */
public without sharing class Farm360LibraryController {
    private static final Integer MAX_RESULTS = 20;
    private static final Set<String> STOP_WORDS = new Set<String>{
        'the', 'and', 'with', 'for', 'are', 'has', 'have', 'on', 'in', 'of', 'my', 'is', 'it', 'its', 'a', 'an', 'to', 'from', 'some', 'leaf', 'plant', 'plants', 'tomato'
    };
    // Category for the filter chips. Physiological disorders are grouped with Nutrition.
    private static final Set<String> PESTS = new Set<String>{ 'fruit borer', 'whitefly', 'aphids', 'thrips', 'leaf miner' };
    private static final Set<String> NUTRITION = new Set<String>{ 'nitrogen deficiency', 'blossom end rot', 'sunscald' };

    public class ArticleView {
        @AuraEnabled
        public String id;
        @AuraEnabled
        public String title;
        @AuraEnabled
        public String crop;
        @AuraEnabled
        public String category;
        @AuraEnabled
        public String summary;
        @AuraEnabled
        public String symptoms;
        @AuraEnabled
        public String treatment;
        @AuraEnabled
        public String weatherCaution;
        @AuraEnabled
        public String escalateIf;
    }

    /**
     * @param term     free text, e.g. "yellow spots with rings"; blank returns every article
     * @param category All, Diseases, Pests or Nutrition
     */
    @AuraEnabled(cacheable=true)
    public static List<ArticleView> search(String term, String category) {
        List<ArticleView> results = new List<ArticleView>();
        try {
            List<String> words = keywords(term);
            String wanted = categoryFor(category);
            // Keep one article per problem; prefer the exact contract title ("Early Blight" over "Tomato – Early Blight").
            Map<String, Knowledge__kav> byProblem = new Map<String, Knowledge__kav>();
            for (Knowledge__kav k : [
                SELECT Id, Title, Crop__c, Symptoms__c, Treatment__c, Weather_Caution__c, Escalate_If__c
                FROM Knowledge__kav
                WHERE PublishStatus = 'Online'
                ORDER BY Title
                LIMIT 200
            ]) {
                String problem = shortTitle(k.Title);
                Knowledge__kav existing = byProblem.get(problem.toLowerCase());
                if (existing == null || (existing.Title != problem && k.Title == problem)) {
                    byProblem.put(problem.toLowerCase(), k);
                }
            }

            List<Scored> scored = new List<Scored>();
            for (Knowledge__kav k : byProblem.values()) {
                ArticleView v = toView(k);
                if (wanted != null && v.category != wanted) {
                    continue;
                }
                String haystack = (v.title + ' ' + (k.Symptoms__c == null ? '' : k.Symptoms__c.stripHtmlTags())).toLowerCase();
                Integer score = 0;
                for (String w : words) {
                    if (haystack.contains(w)) {
                        score++;
                    }
                }
                if (words.isEmpty() || score > 0) {
                    scored.add(new Scored(v, score));
                }
            }
            scored.sort();
            // Keep results that match at least half the search words; if none do, show any partial match.
            Integer threshold = (words.size() + 1) / 2;
            Boolean anyStrong = !scored.isEmpty() && scored[0].score >= threshold;
            for (Scored s : scored) {
                if (results.size() == MAX_RESULTS || (anyStrong && s.score < threshold)) {
                    break;
                }
                results.add(s.view);
            }
        } catch (Exception e) {
            // Public page: fail quietly with no results.
            results.clear();
        }
        return results;
    }

    private static ArticleView toView(Knowledge__kav k) {
        ArticleView v = new ArticleView();
        v.id = k.Id;
        v.title = shortTitle(k.Title);
        v.crop = String.isBlank(k.Crop__c) ? 'Tomato' : k.Crop__c;
        v.category = categoryOf(v.title);
        v.summary = firstBullet(k.Symptoms__c);
        v.symptoms = k.Symptoms__c;
        v.treatment = k.Treatment__c;
        v.weatherCaution = k.Weather_Caution__c;
        v.escalateIf = k.Escalate_If__c;
        return v;
    }

    @TestVisible
    private static String shortTitle(String title) {
        String t = title == null ? '' : title.trim();
        Integer dash = t.indexOf(' – ');
        return dash > 0 ? t.substring(dash + 3).trim() : t;
    }

    @TestVisible
    private static String categoryOf(String shortTitle) {
        String t = shortTitle.toLowerCase();
        if (PESTS.contains(t)) {
            return 'Pest';
        }
        if (NUTRITION.contains(t)) {
            return 'Nutrition';
        }
        return 'Disease';
    }

    private static String categoryFor(String chip) {
        if (chip == 'Diseases') {
            return 'Disease';
        }
        if (chip == 'Pests') {
            return 'Pest';
        }
        if (chip == 'Nutrition') {
            return 'Nutrition';
        }
        return null;
    }

    private static String firstBullet(String html) {
        if (String.isBlank(html)) {
            return '';
        }
        Integer start = html.indexOf('<li>');
        Integer stop = html.indexOf('</li>');
        String text = (start >= 0 && stop > start) ? html.substring(start + 4, stop) : html;
        text = text.stripHtmlTags().trim();
        return text.length() > 0 ? text.substring(0, 1).toUpperCase() + text.substring(1) : text;
    }

    private static List<String> keywords(String term) {
        List<String> words = new List<String>();
        if (String.isBlank(term)) {
            return words;
        }
        for (String w : term.toLowerCase().split('[^a-z0-9]+')) {
            if (w.length() >= 3 && !STOP_WORDS.contains(w)) {
                // Light stemming so "rings" matches "ring", "spots" matches "spot".
                words.add(w.endsWith('s') && w.length() > 3 ? w.removeEnd('s') : w);
            }
        }
        return words;
    }

    private class Scored implements Comparable {
        ArticleView view;
        Integer score;
        Scored(ArticleView view, Integer score) {
            this.view = view;
            this.score = score;
        }
        public Integer compareTo(Object other) {
            Scored o = (Scored) other;
            if (score != o.score) {
                return o.score - score;
            }
            return view.title.compareTo(o.view.title);
        }
    }
}