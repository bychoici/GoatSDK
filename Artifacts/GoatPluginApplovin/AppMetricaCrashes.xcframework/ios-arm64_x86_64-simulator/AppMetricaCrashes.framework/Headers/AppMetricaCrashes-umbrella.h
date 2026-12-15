#ifdef __OBJC__
#import <UIKit/UIKit.h>
#else
#ifndef FOUNDATION_EXPORT
#if defined(__cplusplus)
#define FOUNDATION_EXPORT extern "C"
#else
#define FOUNDATION_EXPORT extern
#endif
#endif
#endif

#import "AMAAppMetricaCrashes.h"
#import "AMAAppMetricaCrashesConfiguration.h"
#import "AMAAppMetricaCrashReporting.h"
#import "AMAAppMetricaPluginReporting.h"
#import "AMAAppMetricaPlugins.h"
#import "AMACrashBacktrace.h"
#import "AMACrashBacktraceFrame.h"
#import "AMACrashEvent.h"
#import "AMACrashEventError.h"
#import "AMACrashFilteringProxy.h"
#import "AMACrashInfo.h"
#import "AMACrashMach.h"
#import "AMACrashObserverConfiguration.h"
#import "AMACrashObserving.h"
#import "AMACrashProviderDelegate.h"
#import "AMACrashProviding.h"
#import "AMACrashSignal.h"
#import "AMACrashThreadInfo.h"
#import "AMACrashType.h"
#import "AMAError.h"
#import "AMAErrorRepresentable.h"
#import "AMAPluginErrorDetails.h"
#import "AMAStackTraceElement.h"
#import "AppMetricaCrashes.h"

FOUNDATION_EXPORT double AppMetricaCrashesVersionNumber;
FOUNDATION_EXPORT const unsigned char AppMetricaCrashesVersionString[];

