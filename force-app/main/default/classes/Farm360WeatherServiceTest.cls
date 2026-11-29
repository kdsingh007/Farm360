/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
@IsTest
private class Farm360WeatherServiceTest {
    private class Mock implements HttpCalloutMock {
        private Integer status;
        private String body;
        Mock(Integer status, String body) {
            this.status = status;
            this.body = body;
        }
        public HttpResponse respond(HttpRequest req) {
            Assert.isTrue(req.getEndpoint().startsWith('callout:Open_Meteo/v1/forecast?latitude=19.9975'), req.getEndpoint());
            Assert.isTrue(req.getEndpoint().contains('hourly=precipitation_probability&forecast_days=2'));
            HttpResponse res = new HttpResponse();
            res.setStatusCode(status);
            res.setBody(body);
            return res;
        }
    }

    private static Farm360WeatherService.Result call(String district) {
        Farm360WeatherService.Request r = new Farm360WeatherService.Request();
        r.district = district;
        return Farm360WeatherService.getWeatherOutlook(new List<Farm360WeatherService.Request>{ r })[0];
    }

    @IsTest
    static void successReturnsHighestHourlyChance() {
        Test.setMock(HttpCalloutMock.class, new Mock(200, '{"hourly":{"time":["a","b","c","d"],"precipitation_probability":[10,75,null,40]}}'));
        Test.startTest();
        Farm360WeatherService.Result res = call('nashik');
        Test.stopTest();

        Assert.areEqual(75, res.maxRainChance);
        Assert.areEqual(Farm360WeatherService.ADVICE_RAIN, res.advice);
    }

    @IsTest
    static void http500ReturnsUnavailable() {
        Test.setMock(HttpCalloutMock.class, new Mock(500, 'Server error'));
        Test.startTest();
        Farm360WeatherService.Result res = call('Nashik');
        Test.stopTest();

        Assert.isNull(res.maxRainChance);
        Assert.areEqual(Farm360WeatherService.ADVICE_UNAVAILABLE, res.advice);
    }
}