//
//  XYAssetUtils.h
//  XYAssetManager
//
//  Created by 李响 on 2019/2/19.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef enum : NSUInteger {
    XYAssetAuthTypePhoto = 0, /// 图片（相册）
    XYAssetAuthTypeAudio,     /// 音频（麦克风）
    XYAssetAuthTypeVideo,     /// 视频（相机）
} XYAssetAuthType;

@interface XYAssetUtils : NSObject

/** 检查隐私权限
 * - type 类型：
 *  XYAssetAuthTypePhoto，在plist文件里设置 Privacy - Photo Library Usage Description
 *  XYAssetAuthTypeAudio，在plist文件里设置 Privacy - Microphone Usage Description
 *  XYAssetAuthTypeVideo，在plist文件里设置 Privacy - Camera Usage Description
 * - isAlert 是否显示弹窗提示 YES则显示弹窗 NO不显示弹窗
 * - callBack 权限结果回调 isPass == YES，则权限通过
 */
+ (void)checkAuth:(XYAssetAuthType)type
          isAlert:(BOOL)isAlert
         callBack:(void (^)(BOOL isPass))callBack;

/** 检查隐私权限 有弹窗提示信息
 * - type 类型：
 *  XYAssetAuthTypePhoto，在plist文件里设置 Privacy - Photo Library Usage Description
 *  XYAssetAuthTypeAudio，在plist文件里设置 Privacy - Microphone Usage Description
 *  XYAssetAuthTypeVideo，在plist文件里设置 Privacy - Camera Usage Description
 * - callBack 权限结果回调 isPass == YES，则权限通过
 */
+ (void)checkAuth:(XYAssetAuthType)type
         callBack:(void (^)(BOOL isPass))callBack;

/** 将视频写入相册（系统相册+自定义相册） (建议先执行方法checkAuth:(XYAssetAuthType)type callBack:(void (*)(BOOL isPass))callBack 或 checkAuth:(XYAssetAuthType)type isAlert:(BOOL)isAlert callBack:(void (*)(BOOL isPass))callBack XYAssetAuthType = XYAssetAuthTypePhoto  对相册隐私权限检测)
 * - parameter:
 * - url 视频资源
 * - collectionTitle 相册名称，相册名称为nil或者@"",则相册名是项目名
 */
+ (void)writeVideoToAbulmWithUrl:(NSURL *)url
                 collectionTitle:(NSString * _Nullable)collectionTitle
               completionHandler:(void (^)(BOOL isSuccess, NSString *error))completionHandler API_AVAILABLE(ios(9.0));

/**
 * 将视频写入相册(系统相册) (建议先执行方法checkAuth:(XYAssetAuthType)type callBack:(void (*)(BOOL isPass))callBack 或 checkAuth:(XYAssetAuthType)type isAlert:(BOOL)isAlert callBack:(void (*)(BOOL isPass))callBack XYAssetAuthType = XYAssetAuthTypePhoto  对相册隐私权限检测)
 */
+ (void)writeVideoToAbulmWithUrl:(NSURL *)url
               completionHandler:(void (^)(BOOL isSuccess, NSError *error, NSString *assetUrlLocalIdentifier))completionHandler API_AVAILABLE(ios(9.0));

/** 将图片写入相册（系统相册+自定义相册） (建议先执行方法checkAuth:(XYAssetAuthType)type callBack:(void (*)(BOOL isPass))callBack 或 checkAuth:(XYAssetAuthType)type isAlert:(BOOL)isAlert callBack:(void (*)(BOOL isPass))callBack XYAssetAuthType = XYAssetAuthTypePhoto  对相册隐私权限检测)
 * - parameter:
 * - image 图片资源
 * - collectionTitle 相册名称，相册名称为nil或者@"",则相册名是项目名
 */
+ (void)writeImageToAbulmWithImage:(UIImage *)image
                   collectionTitle:(NSString * _Nullable)collectionTitle
                 completionHandler:(void (^)(BOOL isSuccess, NSString *error))completionHandler API_AVAILABLE(ios(9.0));

/**
 *将图片写入相册(系统相册) (建议先执行方法checkAuth:(XYAssetAuthType)type callBack:(void (*)(BOOL isPass))callBack 或 checkAuth:(XYAssetAuthType)type isAlert:(BOOL)isAlert callBack:(void (*)(BOOL isPass))callBack XYAssetAuthType = XYAssetAuthTypePhoto  对相册隐私权限检测)
 */
+ (void)writeImageToAbulmWithImage:(UIImage *)image
                 completionHandler:(void (^)(BOOL isSuccess, NSError *error, NSString *assetImageLocalIdentifier))completionHandler API_AVAILABLE(ios(9.0));

/**
 *  返回图片大小（占多少字节）
 * - parameter:
 * - image 图片
 */
+ (NSUInteger)imageCost:(UIImage *)image;

/**
 * 解决图片旋转角度问题（纠正角度问题）
 */
+ (UIImage *)imageOrientationWithImage:(UIImage *)image;

@end

NS_ASSUME_NONNULL_END
