/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Agent action "Get Weather Outlook": 48-hour rain outlook for a district from Open-Meteo
 * (Named Credential Open_Meteo, no auth). Never throws: any problem returns the "unavailable" advice.
 */
public with sharing class Farm360WeatherService {
    public static final Integer RAIN_THRESHOLD = 60;
    public static final String ADVICE_RAIN = 'Rain likely in the next 48 hours. Delay spraying.';
    public static final String ADVICE_DRY = 'No heavy rain expected. Spraying conditions are acceptable.';
    public static final String ADVICE_UNAVAILABLE = 'Weather unavailable. Check the local forecast before spraying.';

    public class Request {
        @InvocableVariable(label='District' description='The farmer district: Nashik, Pune, Ahmednagar or Satara.' required=true)
        public String district;
    }

    public class Result {
        @InvocableVariable(label='Max Rain Chance' description='Highest hourly chance of rain (0-100 percent) over the next 48 hours. Empty when the forecast is unavailable.')
        public Integer maxRainChance;
        @InvocableVariable(label='Advice' description='Spraying advice to give the farmer based on the rain outlook.')
        public String advice;
    }

    @InvocableMethod(
        label='Get Weather Outlook'
        description='Returns the 48-hour rain outlook and spraying advice for a district. Call before recommending any spray.'
    )
    public static List<Result> getWeatherOutlook(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request r : requests) {
            results.add(outlook(r == null ? null : r.district));
        }
        return results;
    }

    public static Result outlook(String district) {
        Result res = new Result();
        res.advice = ADVICE_UNAVAILABLE;
        try {
            District__mdt d = String.isBlank(district) ? null : District__mdt.getInstance(district.trim().toLowerCase().capitalize());
            if (d == null || d.Latitude__c == null || d.Longitude__c == null) {
                return res;
            }
            HttpRequest req = new HttpRequest();
            req.setMethod('GET');
            req.setTimeout(10000);
            req.setEndpoint(
                'callout:Open_Meteo/v1/forecast?latitude=' + d.Latitude__c + '&longitude=' + d.Longitude__c +
                '&hourly=precipitation_probability&forecast_days=2'
            );
            HttpResponse resp = new Http().send(req);
            if (resp.getStatusCode() != 200) {
                return res;
            }
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(resp.getBody());
            List<Object> values = (List<Object>) ((Map<String, Object>) body.get('hourly')).get('precipitation_probability');
            Integer max;
            for (Object v : values) {
                if (v != null && (max == null || ((Decimal) v).intValue() > max)) {
                    max = ((Decimal) v).intValue();
                }
            }
            if (max == null) {
                return res;
            }
            res.maxRainChance = max;
            res.advice = max >= RAIN_THRESHOLD ? ADVICE_RAIN : ADVICE_DRY;
        } catch (Exception e) {
            res.maxRainChance = null;
            res.advice = ADVICE_UNAVAILABLE;
        }
        return res;
    }
}