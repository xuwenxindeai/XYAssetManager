//
//  XYAssetUtils.m
//  XYAssetManager
//
//  Created by 李响 on 2022/3/19.
//

#import "XYAssetUtils.h"
#import <Photos/Photos.h>
#import <XYExtendManager/XYExtendManager.h>

@implementation XYAssetUtils

+ (void)checkAuth:(XYAssetAuthType)type
          isAlert:(BOOL)isAlert
         callBack:(void (^)(BOOL isPass))callBack {
    
    @XYWeakObj(self)
    [XYExtentUtil executeMainForSafe:^{
      @XYStrongObj(self)
        switch (type) {
            case XYAssetAuthTypePhoto:
                [self checkPhotoAuth:isAlert callBack:callBack];
                break;
            case XYAssetAuthTypeVideo:
                [self checkCameraAuth:AVMediaTypeVideo
                              isAlert:isAlert callBack:callBack];
                break;
            case XYAssetAuthTypeAudio:
                [self checkCameraAuth:AVMediaTypeAudio
                              isAlert:isAlert callBack:callBack];
                break;
            default:
                [self checkPhotoAuth:isAlert callBack:callBack];
                break;
        }
    }];
}

+ (void)checkAuth:(XYAssetAuthType)type
         callBack:(void (^)(BOOL))callBack {
    
    @XYWeakObj(self)
    [XYExtentUtil executeMainForSafe:^{
      @XYStrongObj(self)
        [self checkAuth:type isAlert:YES callBack:callBack];
    }];
}

/// 检查相册权限
+ (void)checkPhotoAuth:(BOOL)isAlert
              callBack:(void (^)(BOOL isPass))callBack {
    
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status == PHAuthorizationStatusRestricted) {
        !callBack?:callBack(NO);
        if (isAlert) {
           [self unableAccessPermissions:@"无法访问您的相册权限"];
        }
    } else if (status == PHAuthorizationStatusDenied) {
        !callBack?:callBack(NO);
        if (isAlert) {
            [self expectAccessPermissions:@"开启相册权限"
                                  message:[NSString stringWithFormat:@"“%@”想访问您的照片，开启后即可使用相册图片", XYBUNDLE_PROJECT_NAME]];
        }
    } else if (status == PHAuthorizationStatusAuthorized) {
        !callBack?:callBack(YES);
    } else if (status == PHAuthorizationStatusNotDetermined) {
        [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
            [XYExtentUtil executeMainForSafe:^{
                !callBack?:callBack(status == PHAuthorizationStatusAuthorized);
            }];
        }];
    }
}

/// 检查相机权限
+ (void)checkCameraAuth:(AVMediaType)type
                isAlert:(BOOL)isAlert
               callBack:(void (^)(BOOL isPass))callBack {
    
     AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:type];
    if (status == AVAuthorizationStatusRestricted) {
        !callBack?:callBack(NO);
        if (isAlert) {
            if (type == AVMediaTypeAudio) {
                [self unableAccessPermissions:@"无法访问您的麦克风权限"];
            } else if (type == AVMediaTypeVideo){
                [self unableAccessPermissions:@"无法访问您的相机权限"];
            }
        }
    } else if (status == AVAuthorizationStatusDenied) {
        !callBack?:callBack(NO);
        if (isAlert) {
            if (type == AVMediaTypeAudio) {
                [self expectAccessPermissions:@"开启麦克风权限"
                                      message:[NSString stringWithFormat:@"“%@”想访问您的麦克风，开启之后即可录音或播音", XYBUNDLE_PROJECT_NAME] ];
            } else if (type == AVMediaTypeVideo){
                [self expectAccessPermissions:@"开启相机权限"
                                      message:[NSString stringWithFormat:@"“%@”想访问您的相机，开启之后即可拍照或者拍摄", XYBUNDLE_PROJECT_NAME]];
            }
        }
    } else if (status == AVAuthorizationStatusAuthorized) {
        !callBack?:callBack(YES);
    } else if (status == AVAuthorizationStatusNotDetermined) {
        [AVCaptureDevice requestAccessForMediaType:type completionHandler:^(BOOL granted) {
            [XYExtentUtil executeMainForSafe:^{
                !callBack?:callBack(granted);
            }];
        }];
    }
}

/// 无法访问您的权限
+ (void)unableAccessPermissions:(NSString *)title {
    
    [XYExtentUtil executeMainForSafe:^{
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:title
                                                                                 message:@""
                                                                          preferredStyle: UIAlertControllerStyleAlert];
        [alertController addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@",@"确定"]
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction * _Nonnull action) { }]];
        [[XYWindowUtil currentController] presentViewController:alertController
                                                       animated:YES
                                                     completion:nil];
    }];
}

/// 推荐打开权限
+ (void)expectAccessPermissions:(NSString *)title message:(NSString *)message {
    @XYWeakObj(self)

    [XYExtentUtil executeMainForSafe:^{
      @XYStrongObj(self)
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:title
                                                                                 message:message
                                                                          preferredStyle:UIAlertControllerStyleAlert];
        [alertController addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@",@"以后再说"]
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction * _Nonnull action) {
        }]];
        [alertController addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@",@"设置"]
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction * _Nonnull action) {
            [self jumpToSetting];
        }]];
        [[XYWindowUtil currentController] presentViewController:alertController
                                                       animated:YES
                                                     completion:nil];
    }];
}

+ (void)writeVideoToAbulmWithUrl:(NSURL *)url
                 collectionTitle:(NSString *)collectionTitle
               completionHandler:(void (^)(BOOL, NSString * _Nonnull))completionHandler {
    
    @XYWeakObj(self)
    [self writeVideoToAbulmWithUrl:url
                 completionHandler:^(BOOL success, NSError *error, NSString *assetUrlLocalIdentifier) {
        @XYStrongObj(self)
        if (success) {
            [self writeAssetToCustomCollection:collectionTitle
                          assetLocalIdentifier:assetUrlLocalIdentifier
                             completionHandler:completionHandler];
        } else {
            [XYExtentUtil executeMainForSafe:^{
                !completionHandler?:completionHandler(NO, error.localizedDescription);
            }];
        }
    }];
}

/// 保存视频资源到系统相册
+ (void)writeVideoToAbulmWithUrl:(NSURL *)url
               completionHandler:(void (^)(BOOL, NSError * _Nonnull, NSString * _Nonnull))completionHandler {
    __block NSString *assetUrlLocalIdentifier = nil;
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        //保存图片A到"相机胶卷"中
        if (@available(iOS 9.0, *)) {
            assetUrlLocalIdentifier = [PHAssetCreationRequest creationRequestForAssetFromVideoAtFileURL:url].placeholderForCreatedAsset.localIdentifier;
        }
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        !completionHandler?:completionHandler(success, error, assetUrlLocalIdentifier);
    }];
}

+ (void)writeImageToAbulmWithImage:(UIImage *)image
                   collectionTitle:(NSString *)collectionTitle
                 completionHandler:(void (^)(BOOL, NSString * _Nonnull))completionHandler {
    @XYWeakObj(self)
    [self writeImageToAbulmWithImage:image
                   completionHandler:^(BOOL success, NSError *error, NSString *assetImageLocalIdentifier) {
        @XYStrongObj(self)
        if (success){
            [self writeAssetToCustomCollection:collectionTitle
                          assetLocalIdentifier:assetImageLocalIdentifier
                             completionHandler:completionHandler];
        } else {
            [XYExtentUtil executeMainForSafe:^{
                !completionHandler?:completionHandler(NO, error.localizedDescription);
            }];
        }
    }];
}

/// 保存图片资源到系统相册
+ (void)writeImageToAbulmWithImage:(UIImage *)image
                 completionHandler:(void (^)(BOOL, NSError * _Nonnull, NSString * _Nonnull))completionHandler {
    
    __block NSString *assetImageLocalIdentifier = nil;
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        //保存图片A到"相机胶卷"中
        if (@available(iOS 9.0, *)) {
            assetImageLocalIdentifier = [PHAssetCreationRequest creationRequestForAssetFromImage:image].placeholderForCreatedAsset.localIdentifier;
        }
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        !completionHandler?:completionHandler(success,error,assetImageLocalIdentifier);
    }];
}

/// 添加资源到自定义相册
+ (void)writeAssetToCustomCollection:(NSString * _Nullable)collectionTitle
                assetLocalIdentifier:(NSString *)assetLocalIdentifier
                   completionHandler:(void (^)(BOOL isSuccess, NSString * _Nonnull error))completionHandler {
    // 获得相簿
    @XYWeakObj(self)
    [self getAssetCollection:collectionTitle
                    callBack:^(PHAssetCollection * _Nullable assetCollection) {
        @XYStrongObj(self)
        if (assetCollection){
            [self addCameraAssetToAlbum:assetLocalIdentifier
                        assetCollection:assetCollection
                      completionHandler:^(BOOL success, NSError *error) {
                [XYExtentUtil executeMainForSafe:^{
                    !completionHandler?:completionHandler(success, error.localizedDescription);
                }];
            }];
        } else {
            [XYExtentUtil executeMainForSafe:^{
                !completionHandler?:completionHandler(NO, @"获取相册失败");
            }];
        }
    }];
}

/// 添加相机资源到自定义相册
+ (void)addCameraAssetToAlbum:(NSString *)assetLocalIdentifier
              assetCollection:(PHAssetCollection *)assetCollection
            completionHandler:(void(^)(BOOL success, NSError *error))completionHandler {
    
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        // 添加"相机胶卷"中的资源A到"相簿"D中，获取图片
        PHAsset *asset = [PHAsset fetchAssetsWithLocalIdentifiers:@[assetLocalIdentifier] options:nil].lastObject;
        // 添加图片到相簿中的请求
        PHAssetCollectionChangeRequest *request = [PHAssetCollectionChangeRequest changeRequestForAssetCollection:assetCollection];
        // 添加图片到相簿
        [request insertAssets:@[asset]
                    atIndexes:[NSIndexSet indexSetWithIndex:0]];
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        completionHandler(success, error);
    }];
}

///获取自定义相册
+ (void)getAssetCollection:(NSString * _Nullable)collectionTitle
                  callBack:(void(^)(PHAssetCollection * __nullable assetCollection))callBack {
    if (!collectionTitle || collectionTitle.length == 0) {
        collectionTitle = XYBUNDLE_PROJECT_NAME;
    }
    
    /// 查找相册
    PHFetchResult<PHAssetCollection *> *assetCollections = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum subtype:PHAssetCollectionSubtypeAlbumRegular options:nil];
    for (PHAssetCollection *assetCollection in assetCollections) {
        if ([assetCollection.localizedTitle isEqualToString:collectionTitle]) {
            callBack(assetCollection);
            return ;
        }
    }
    
    /// 创建相册
    NSError *error = nil;
    __block NSString *assetCollectionLocalIdentifier = nil;
    [[PHPhotoLibrary sharedPhotoLibrary] performChangesAndWait:^{
        assetCollectionLocalIdentifier = [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:collectionTitle].placeholderForCreatedAssetCollection.localIdentifier;
    } error:&error];
    if (error) {
        callBack(nil);
    } else {
        PHAssetCollection *assetCollection = [PHAssetCollection fetchAssetCollectionsWithLocalIdentifiers:@[assetCollectionLocalIdentifier] options:nil].lastObject;
        callBack(assetCollection);
    }
}

+ (NSUInteger)imageCost:(UIImage *)image {
    CGImageRef cgImage = image.CGImage;
    if (!cgImage) return 1;
    CGFloat height = CGImageGetHeight(cgImage);
    size_t bytesPerRow = CGImageGetBytesPerRow(cgImage);
    NSUInteger cost = bytesPerRow * height;
    if (cost == 0) cost = 1;
    return cost;
}

+ (UIImage *)imageOrientationWithImage:(UIImage *)image {
    
    if (image.imageOrientation == UIImageOrientationUp) {
        return image;
    }
    CGAffineTransform transform = CGAffineTransformIdentity;
    switch (image.imageOrientation) {
        case UIImageOrientationDown:
        case UIImageOrientationDownMirrored:
            transform = CGAffineTransformTranslate(transform,
                                                   image.size.width,
                                                   image.size.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
        case UIImageOrientationLeft:
        case UIImageOrientationLeftMirrored:
            transform = CGAffineTransformTranslate(transform,
                                                   image.size.width,
                                                   0);
            transform = CGAffineTransformRotate(transform, M_PI_2);
            break;
        case UIImageOrientationRight:
        case UIImageOrientationRightMirrored:
            transform = CGAffineTransformTranslate(transform, 0, image.size.height);
            transform = CGAffineTransformRotate(transform, -M_PI_2);
            break;
        default:
            break;
    }
    
    switch (image.imageOrientation) {
        case UIImageOrientationUpMirrored:
        case UIImageOrientationDownMirrored:
            transform = CGAffineTransformTranslate(transform, image.size.width, 0);
            transform = CGAffineTransformScale(transform, -1, 1);
            break;
        case UIImageOrientationLeftMirrored:
        case UIImageOrientationRightMirrored:
            transform = CGAffineTransformTranslate(transform, image.size.height, 0);
            transform = CGAffineTransformScale(transform, -1, 1);
            break;
        default:
            break;
    }
    
    CGContextRef ctx = CGBitmapContextCreate(NULL,
                                             image.size.width,
                                             image.size.height,
                                             CGImageGetBitsPerComponent(image.CGImage),
                                             0,
                                             CGImageGetColorSpace(image.CGImage),
                                             CGImageGetBitmapInfo(image.CGImage));
    CGContextConcatCTM(ctx, transform);
    switch (image.imageOrientation) {
        case UIImageOrientationLeft:
        case UIImageOrientationLeftMirrored:
        case UIImageOrientationRight:
        case UIImageOrientationRightMirrored:
            CGContextDrawImage(ctx,
                               CGRectMake(0,
                                          0,
                                          image.size.height,
                                          image.size.width),
                               image.CGImage);
            break;
        default:
            CGContextDrawImage(ctx, CGRectMake(0,
                                               0,
                                               image.size.width
                                               ,image.size.height),
                               image.CGImage);
            break;
    }
    
    CGImageRef cgimg = CGBitmapContextCreateImage(ctx);
    UIImage *img = [UIImage imageWithCGImage:cgimg];
    CGContextRelease(ctx);
    CGImageRelease(cgimg);
    return img;
}

+ (void)jumpToSetting {
    
    NSURL *url = [NSURL URLWithString: UIApplicationOpenSettingsURLString];
    if ([[UIApplication sharedApplication] canOpenURL:url]) {
        if (@available(iOS 10.0, *)){
            [[UIApplication sharedApplication] openURL:url options:@{ } completionHandler:nil];
        } else {
            #pragma clang diagnostic push
            #pragma clang diagnostic ignored "-Wdeprecated-declarations"
            [[UIApplication sharedApplication] openURL:url];
            #pragma clang diagnostic pop
        }
    }
}

@end
