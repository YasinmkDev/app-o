# Credibanco SDK Setup Guide for Real Device Testing

## 🚨 **CRITICAL: Current Status**
Your current implementation is using **MOCK DATA** and will **NOT WORK** on real Credibanco devices. Follow this guide to make it production-ready.

## 📋 **Required Steps for Real Device Testing**

### 1. **Obtain Credibanco SDK**
- Contact Credibanco to get the official `credibancoSDK-release.aar` file
- Ensure you have the correct version: **1.1.0.3** or higher

### 2. **Add SDK to Project**
```bash
# Create libs directory in android/app/
mkdir android/app/libs

# Copy the AAR file to libs directory
cp credibancoSDK-release.aar android/app/libs/
```

### 3. **Update build.gradle (app level)**
```gradle
// In android/app/build.gradle, add:
dependencies {
    implementation(files("libs/credibancoSDK-release.aar"))
    // ... other dependencies
}
```

### 4. **Enable Real SDK Implementation**
In `android/app/src/main/kotlin/com/example/resturantpos/CredibanCoBridge.kt`:

#### Uncomment SDK imports:
```kotlin
import com.credibanco.sdk.IntegrationClientSDK
import com.credibanco.sdk.ResultIntegrationSDK
import com.credibanco.sdk.IntegrationPeripherialSDK
import com.credibanco.sdk.ResultPeripheralSDK
```

#### Uncomment constants:
```kotlin
companion object {
    const val RESULT_SELL_CODE = 6000
    const val RESULT_QR_SELL_CODE = 8000
    const val RESULT_CANCEL_CODE = 0
    // ... all other constants
}
```

#### Uncomment interface implementation:
```kotlin
class CredibanCoBridge(
    private val activity: Activity,
    private val context: Context
) : MethodCallHandler, ResultIntegrationSDK {
    // ... existing code
    
    override fun resultActivity(activityResult: ActivityResult) {
        // ... uncomment the entire implementation
    }
}
```

### 5. **Replace Mock Methods with Real SDK Calls**

#### Card Sale Method:
```kotlin
private fun processCardSale(amount: String, tax: String, tip: String, iac: String, result: Result) {
    try {
        pendingResult = result
        
        IntegrationClientSDK.getSmartPosInstance().startSellSDK(
            activity,
            amount,
            tax,
            tip,
            iac,
            HASH_CODE,
            null, // firstParameter (for Wizeo payments)
            null, // subExtraInfo (for Wizeo payments)
            this  // ResultIntegrationSDK interface
        )
    } catch (e: Exception) {
        Log.e(TAG, "Error processing card sale", e)
        result.error("CARD_SALE_ERROR", "Failed to process card sale: ${e.message}", null)
    }
}
```

#### Void Method:
```kotlin
private fun processVoid(receiptId: String, result: Result) {
    try {
        pendingResult = result
        
        IntegrationClientSDK.getSmartPosInstance().startAnnulment(
            activity,
            receiptId,
            HASH_CODE,
            this
        )
    } catch (e: Exception) {
        Log.e(TAG, "Error processing void", e)
        result.error("VOID_ERROR", "Failed to process void: ${e.message}", null)
    }
}
```

#### QR Sale Method:
```kotlin
private fun processQRSale(amount: String, tax: String, tip: String, iac: String, result: Result) {
    try {
        pendingResult = result
        
        IntegrationClientSDK.getSmartPosInstance().startSellQR(
            activity,
            amount,
            tax,
            tip,
            iac,
            HASH_CODE,
            null, // firstParameter
            null, // subExtraInfo
            this
        )
    } catch (e: Exception) {
        Log.e(TAG, "Error processing QR sale", e)
        result.error("QR_SALE_ERROR", "Failed to process QR sale: ${e.message}", null)
    }
}
```

### 6. **Verify Manifest Permissions**
Ensure `android/app/src/main/AndroidManifest.xml` has:
```xml
<uses-permission
    android:name="android.permission.QUERY_ALL_PACKAGES"
    tools:ignore="QueryAllPackagesPermission" />
```

### 7. **Test on Real Devices**
- **N86**: Android 7+ compatible
- **N6**: Android 7+ compatible  
- **UN20**: Android 10+ compatible

## 🔍 **Testing Checklist**

### Before Testing:
- [ ] SDK AAR file added to project
- [ ] All imports uncommented
- [ ] All constants uncommented
- [ ] Interface implementation uncommented
- [ ] Mock methods replaced with real SDK calls
- [ ] Manifest permissions verified
- [ ] Credibanco SmartPos app installed on device

### During Testing:
- [ ] Card payments work
- [ ] QR payments work
- [ ] Void transactions work
- [ ] Receipt printing works
- [ ] Error handling works
- [ ] Cancellation handling works

## 🚨 **Common Issues & Solutions**

### Issue: "App not found" error
**Solution**: Ensure Credibanco SmartPos app is installed on the device

### Issue: "SDK not available" error
**Solution**: Check if AAR file is properly added to dependencies

### Issue: Payment always returns mock data
**Solution**: Ensure you've uncommented all real SDK implementations

### Issue: App crashes on payment
**Solution**: Check logs for missing permissions or interface implementation

## 📞 **Support**
- Contact Credibanco technical support for SDK issues
- Ensure you have valid hash code for your application
- Verify device compatibility before testing

## ⚠️ **Important Notes**
1. **Hash Code**: The hash code `c7LgS+k=` is for development. You'll need a production hash code from Credibanco.
2. **Device Requirements**: Only works on Credibanco-certified devices (N86, N6, UN20).
3. **App Store**: Your app must be approved by Credibanco to be distributed through their app store.
4. **Testing**: Always test on real devices before production deployment.

## 🎯 **Next Steps**
1. Obtain official SDK from Credibanco
2. Follow setup guide above
3. Test on real Credibanco device
4. Submit for Credibanco certification
5. Deploy to production

---

**Remember**: Your current implementation is ready for real integration once you obtain the official SDK and follow these steps!
