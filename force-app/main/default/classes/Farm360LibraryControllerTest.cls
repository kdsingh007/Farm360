/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
@IsTest
private class Farm360LibraryControllerTest {
    private static Id publish(String title, String url, String symptoms) {
        Knowledge__kav k = new Knowledge__kav(
            Title = title,
            UrlName = url,
            Symptoms__c = symptoms,
            Treatment__c = '<ol><li>Do something.</li></ol>',
            Weather_Caution__c = 'Do not spray before rain.',
            Escalate_If__c = 'More than 30% of plants affected.'
        );
        insert k;
        Id articleId = [SELECT KnowledgeArticleId FROM Knowledge__kav WHERE Id = :k.Id].KnowledgeArticleId;
        KbManagement.PublishingService.publishArticle(articleId, true);
        return k.Id;
    }

    @TestSetup
    static void setup() {
        publish('Early Blight', 'f360-test-early-blight', '<ul><li>brown spots with rings on lower leaves</li></ul>');
        publish('Tomato – Early Blight', 'f360-test-tomato-early-blight', '<ul><li>older duplicate article</li></ul>');
        publish('Whitefly', 'f360-test-whitefly', '<ul><li>tiny white insects under leaves</li></ul>');
        publish('Nitrogen Deficiency', 'f360-test-nitrogen', '<ul><li>older leaves turning pale yellow</li></ul>');
    }

    @IsTest
    static void searchRanksMatchesAndDeduplicates() {
        List<Farm360LibraryController.ArticleView> res = Farm360LibraryController.search('yellow spots with rings', 'All');

        Assert.areEqual(1, res.size(), 'Only Early Blight matches at least half the words');
        Assert.areEqual('Early Blight', res[0].title, 'Contract title preferred over the duplicate');
        Assert.areEqual('Brown spots with rings on lower leaves', res[0].summary);
        Assert.areEqual('Disease', res[0].category);
        Assert.areEqual('More than 30% of plants affected.', res[0].escalateIf);

        List<Farm360LibraryController.ArticleView> weak = Farm360LibraryController.search('pale yellow fruit', 'All');
        Assert.areEqual('Nitrogen Deficiency', weak[0].title, 'Falls back to partial matches when none is strong');
    }

    @IsTest
    static void blankSearchAndCategoryFilter() {
        Assert.areEqual(3, Farm360LibraryController.search('', 'All').size(), 'One card per problem');
        List<Farm360LibraryController.ArticleView> pests = Farm360LibraryController.search(null, 'Pests');
        Assert.areEqual(1, pests.size());
        Assert.areEqual('Whitefly', pests[0].title);
        Assert.areEqual('Nutrition', Farm360LibraryController.search('', 'Nutrition')[0].category);
    }
}