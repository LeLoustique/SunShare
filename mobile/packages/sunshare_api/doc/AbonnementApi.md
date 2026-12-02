# sunshare_api.api.AbonnementApi

## Load the API package
```dart
import 'package:sunshare_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**listSubscriptionPlans**](AbonnementApi.md#listsubscriptionplans) | **GET** /api/v1/subscription/plans | List Subscription Plans
[**openSubscriptionPortal**](AbonnementApi.md#opensubscriptionportal) | **POST** /api/v1/me/subscription/portal | Open Subscription Portal
[**readMySubscription**](AbonnementApi.md#readmysubscription) | **GET** /api/v1/me/subscription | Read My Subscription
[**startSubscriptionCheckout**](AbonnementApi.md#startsubscriptioncheckout) | **POST** /api/v1/me/subscription/checkout | Start Subscription Checkout


# **listSubscriptionPlans**
> BuiltList<PlanOut> listSubscriptionPlans()

List Subscription Plans

Formules proposées (mensuelle, annuelle), aux prix TTC fixés dans Stripe.

### Example
```dart
import 'package:sunshare_api/api.dart';
// TODO Configure OAuth2 access token for authorization: OAuth2PasswordBearer
//defaultApiClient.getAuthentication<OAuth>('OAuth2PasswordBearer').accessToken = 'YOUR_ACCESS_TOKEN';

final api = SunshareApi().getAbonnementApi();

try {
    final response = api.listSubscriptionPlans();
    print(response);
} catch on DioException (e) {
    print('Exception when calling AbonnementApi->listSubscriptionPlans: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BuiltList&lt;PlanOut&gt;**](PlanOut.md)

### Authorization

[OAuth2PasswordBearer](../README.md#OAuth2PasswordBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **openSubscriptionPortal**
> RedirectOut openSubscriptionPortal()

Open Subscription Portal

Portail client Stripe : moyen de paiement, factures, changement de formule, résiliation.

### Example
```dart
import 'package:sunshare_api/api.dart';
// TODO Configure OAuth2 access token for authorization: OAuth2PasswordBearer
//defaultApiClient.getAuthentication<OAuth>('OAuth2PasswordBearer').accessToken = 'YOUR_ACCESS_TOKEN';

final api = SunshareApi().getAbonnementApi();

try {
    final response = api.openSubscriptionPortal();
    print(response);
} catch on DioException (e) {
    print('Exception when calling AbonnementApi->openSubscriptionPortal: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RedirectOut**](RedirectOut.md)

### Authorization

[OAuth2PasswordBearer](../README.md#OAuth2PasswordBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **readMySubscription**
> SubscriptionOut readMySubscription()

Read My Subscription

### Example
```dart
import 'package:sunshare_api/api.dart';
// TODO Configure OAuth2 access token for authorization: OAuth2PasswordBearer
//defaultApiClient.getAuthentication<OAuth>('OAuth2PasswordBearer').accessToken = 'YOUR_ACCESS_TOKEN';

final api = SunshareApi().getAbonnementApi();

try {
    final response = api.readMySubscription();
    print(response);
} catch on DioException (e) {
    print('Exception when calling AbonnementApi->readMySubscription: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SubscriptionOut**](SubscriptionOut.md)

### Authorization

[OAuth2PasswordBearer](../README.md#OAuth2PasswordBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startSubscriptionCheckout**
> RedirectOut startSubscriptionCheckout(checkoutRequest)

Start Subscription Checkout

Page de paiement Stripe pour souscrire ; le premier mois est offert s'il n'a jamais servi.

### Example
```dart
import 'package:sunshare_api/api.dart';
// TODO Configure OAuth2 access token for authorization: OAuth2PasswordBearer
//defaultApiClient.getAuthentication<OAuth>('OAuth2PasswordBearer').accessToken = 'YOUR_ACCESS_TOKEN';

final api = SunshareApi().getAbonnementApi();
final CheckoutRequest checkoutRequest = ; // CheckoutRequest | 

try {
    final response = api.startSubscriptionCheckout(checkoutRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling AbonnementApi->startSubscriptionCheckout: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **checkoutRequest** | [**CheckoutRequest**](CheckoutRequest.md)|  | 

### Return type

[**RedirectOut**](RedirectOut.md)

### Authorization

[OAuth2PasswordBearer](../README.md#OAuth2PasswordBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

