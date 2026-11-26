//
//  AppsFlyerSdkManager.h
//  AppsFlyerSdkManager
//
//  Created by Adminstration on 2021/8/26.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN

#define PLUGIN_AF_VERSION @"1.12.0"
#define AF_VERSION @"7.0.4"

@interface AppsFlyerSdkManager : NSObject

+(instancetype)shared;

- (NSDictionary *)getPluginVersions;

#pragma mark - init front
-(void)isOpenDebug:(BOOL)isdebug;

-(void)appsflyerATTWithWaitTime:(NSNumber*)waitTime;

-(void)sendCustomUserId:(NSString*)customUserId;

#pragma mark - init
/// 在 didFinishLaunching / initSDK 路径配置 devKey、App ID 等，不调用 start。
-(void)initAppsFlyerWithAppId:(NSString*)appId devKey:(NSString*)devKey;

/// Scene 工程下在 UIApplicationDidBecomeActive 调用 start（AppsFlyer 官方 SceneDelegate 兼容）。
-(void)sendLaunch;

#pragma mark - event

-(void)logEventAppsFlyerWithEvent:(NSString*)event
                           userId:(NSString *)userId
                       valuesDict:(NSMutableDictionary*)valuesDict;

-(void)logEventAppsFlyerPurchaseWithEvent:(NSString*)event
                                       userId:(NSString *)userId
                                        price:(NSNumber*)price
                                     currency:(NSString*)currency;

#pragma mark - other
-(NSString *)SDKVersion;

-(NSString *)getAppsFlyerUID;

- (void)setGDPRConsentData:(NSArray *)consentData;

#pragma mark - attributionCallBack
- (void)kolAttributionCallback:(void(^_Nullable)(NSString *network,NSString *campaign,NSString *adgroup,NSString *creative,NSString *ext))callBack;

- (void)onConversionDataCallback:(void(^_Nullable)(NSDictionary *installData))callBack;

- (void)registerUninstall:(NSData *)deviceToken;

- (BOOL)continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void (^ _Nullable)(NSArray * _Nullable restorableObjects))restorationHandler;

- (void)handleOpenUrl:(nullable NSURL *)url options:(nullable NSDictionary *)options;

- (void)handlePushNotification:(nullable NSDictionary *)userInfo;


@end

NS_ASSUME_NONNULL_END
