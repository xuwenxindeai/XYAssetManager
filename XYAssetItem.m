//
//  XYAssetItem.m
//  XYAssetManager
//
//  Created by 李响 on 2020/3/9.
//

#import "XYAssetItem.h"
#import <SDWebImage/SDWebImage.h>
#import "XYAssetManager.h"
#import <XYExtendManager/XYExtendManager.h>

@interface XYAssetItem()

@property(nonatomic, copy)void(^progressHandler)(double progress);
@property(nonatomic, copy)void(^completionHandler)(XYAssetItem * _Nullable);

@end

@implementation XYAssetItem{
    BOOL _checkIfInCloud; //保存状态避免重复检查
    BOOL _isAssetInCloud;
    PHImageRequestID _requestId;
 }

- (instancetype)init{
    self = [super init];
    if (self) {
        _checkIfInCloud = false;
        _isAssetInCloud = false;
        _status = XYAssetCloudStatusNone;
        _userInfo = [NSMutableDictionary dictionary];
    }
    return self;
}

- (BOOL)isVideo {
  
    return _phasset.mediaType == PHAssetMediaTypeVideo;
}

- (BOOL)isImage {
   
    return _phasset.mediaType == PHAssetMediaTypeImage;
}

-(void)fetchImageWithThumbnail:(void (^)(UIImage * _Nullable))completionHandler {
   
    [self fetchImage:XYAssetImageTypeThumbnail handler:completionHandler];
}

- (void)fetchImage:(XYAssetImageType)type
           handler:(void (^)(UIImage * _Nullable))completionHandler {
  
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        CGSize size = CGSizeZero;
        switch (type) {
            case XYAssetImageTypeThumbnail:{
                UIImage *image = [[XYAssetManager shareInstance].memoryCache
                                  objectForKey:self.phasset.localIdentifier];
                if (image) {
                    [XYExtentUtil executeMainForSafe:^{
                        !completionHandler?:completionHandler(image);
                    }];
                    return;
                }
                size = CGSizeMake([UIScreen mainScreen].bounds.size.width/4.0,
                               [UIScreen mainScreen].bounds.size.width/4.0);
            }break;
            case XYAssetImageTypeMiddle:
                size = CGSizeMake([UIScreen mainScreen].bounds.size.width/2.0,
                               [UIScreen mainScreen].bounds.size.width/2.0);
                break;
            case XYAssetImageTypeOrigin:
                size = PHImageManagerMaximumSize;
                break;
            default:
                break;
       }

        PHImageRequestOptions *option = [[PHImageRequestOptions alloc] init];
        option.synchronous = YES;
        option.networkAccessAllowed = YES;
//        option.version = PHImageRequestOptionsVersionOriginal;
//        option.deliveryMode = PHImageRequestOptionsDeliveryModeHighQualityFormat;
        PHImageManager * defaultManager = [PHImageManager defaultManager];
        [defaultManager requestImageForAsset:self.phasset
                                  targetSize:size
                                 contentMode:PHImageContentModeAspectFill
                                     options:option
                               resultHandler:^(UIImage * _Nullable result,
                                               NSDictionary * _Nullable info) {
            if (result) {
                UIImage *image = [SDImageCoderHelper decodedImageWithImage:result];
                XYAssetManager *manager = [XYAssetManager shareInstance];
                [manager.memoryCache setObject:image
                                        forKey:self.phasset.localIdentifier
                                          cost:image.sd_memoryCost];
                [XYExtentUtil executeMainForSafe:^{
                    !completionHandler?:completionHandler(image);
                }];
            }
        }];
    });
}

- (void)fetchVideoWithData:(void (^)(NSData * _Nullable, NSURL * _Nullable))completionHandler {
 
    [self fetchVideoWithAvUrlAsset:^(AVURLAsset * _Nullable urlAsset) {
        NSURL *url = urlAsset.URL;
        NSData *data = [NSData dataWithContentsOfURL:url];
        
        [XYExtentUtil executeMainForSafe:^{
            !completionHandler?:completionHandler(data, url);
        }];
    }];

}

- (void)fetchVideoWithAvUrlAsset:(void (^)(AVURLAsset * _Nullable))completionHandler {
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        PHVideoRequestOptions *option = [[PHVideoRequestOptions alloc] init];
//        option.version = PHVideoRequestOptionsVersionOriginal;
//        option.deliveryMode = PHVideoRequestOptionsDeliveryModeHighQualityFormat;
        option.networkAccessAllowed = YES;
        PHImageManager *manager = [PHImageManager defaultManager];
        [manager requestAVAssetForVideo: self.phasset
                                options:option
                          resultHandler:^(AVAsset * _Nullable asset, AVAudioMix * _Nullable audioMix, NSDictionary * _Nullable info) {
            AVURLAsset *urlAsset = (AVURLAsset *)asset;
            [XYExtentUtil executeMainForSafe:^{
                !completionHandler?:completionHandler(urlAsset);
            }];
        }];
    });
}

- (BOOL)checkAssetInCloud {
    
     if (self.phasset == nil || (![self isVideo] && ![self isImage])) {
         //只检查了图片和视频资源是否在云上
         return NO;
     }
     
     /// 判断是否检查过
     if (_checkIfInCloud) { return _isAssetInCloud; }
     PHImageManager * defaultManager = [PHImageManager defaultManager];
     dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
     __block BOOL isInICloud = NO;
     @autoreleasepool {
         if ([self isVideo]) {
             PHVideoRequestOptions *option = [[PHVideoRequestOptions alloc] init];
//             option.version = PHVideoRequestOptionsVersionOriginal;
//             option.deliveryMode = PHVideoRequestOptionsDeliveryModeHighQualityFormat;
             [defaultManager requestAVAssetForVideo:self.phasset
                                            options:option
                                      resultHandler:^(AVAsset * avAsset,
                                                      AVAudioMix * audioMix,
                                                      NSDictionary * info) {
                 if (!avAsset) { isInICloud = YES; }
                 dispatch_semaphore_signal(semaphore);
             }];
         } else if ([self isImage]) {
             PHImageRequestOptions *options = [PHImageRequestOptions new];
//             options.version = PHImageRequestOptionsVersionOriginal;
//             options.deliveryMode = PHImageRequestOptionsDeliveryModeHighQualityFormat;
             options.synchronous = YES;
             
             if (@available(iOS 13, *)) {
                 [defaultManager requestImageDataAndOrientationForAsset:self.phasset
                                                                options: options
                                                          resultHandler:^(NSData * _Nullable imageData, NSString * _Nullable dataUTI, CGImagePropertyOrientation orientation, NSDictionary * _Nullable info) {
                     if ([[info objectForKey:PHImageResultIsInCloudKey] boolValue] && !imageData) {
                         isInICloud = YES;
                     }
                     dispatch_semaphore_signal(semaphore);
                 }];
             } else {
                 
                 [defaultManager requestImageDataForAsset:self.phasset
                                                  options:options
                                            resultHandler:^(NSData * _Nullable imageData,
                                                            NSString * _Nullable dataUTI,
                                                            UIImageOrientation orientation,
                                                            NSDictionary * _Nullable info) {
                     if ([[info objectForKey:PHImageResultIsInCloudKey] boolValue] && !imageData) {
                         isInICloud = YES;
                     }
                     dispatch_semaphore_signal(semaphore);
                 }];
             }
         }
         dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
     }
     _checkIfInCloud = true;
     _isAssetInCloud = isInICloud;
     return isInICloud;
}

- (void)requestCloudData:(void (^)(double))progressHandler
          completion:(void (^)(XYAssetItem * _Nonnull))completionHandler {
    
     self.progressHandler = progressHandler;
     self.completionHandler = completionHandler;
     self.status = XYAssetCloudStatusDownloading;
     [self isImage]?[self requestImageFromCloud]:[self requestVideoFromCloud];
}

/// 从云上获取图片
- (void)requestImageFromCloud {
    
     @XYWeakObj(self)
     PHImageRequestOptions *option = [PHImageRequestOptions new];
     option.networkAccessAllowed = YES;
//     option.resizeMode = PHImageRequestOptionsResizeModeFast;
//     option.version = PHImageRequestOptionsVersionOriginal;
//     option.deliveryMode = PHImageRequestOptionsDeliveryModeHighQualityFormat;
     option.progressHandler = ^(double progress,
                                 NSError *__nullable error,
                                 BOOL *stop,
                                 NSDictionary *__nullable info) {
         [XYExtentUtil executeMainForSafe:^{
             @XYStrongObj(self)
             !self.progressHandler?:self.progressHandler(progress);
         }];
     };
     
     PHImageManager * manager = [PHImageManager defaultManager];
     _requestId = [manager requestImageDataForAsset:self.phasset
                                            options:option
                                      resultHandler:^(NSData * _Nullable imageData,
                                                      NSString * _Nullable dataUTI,
                                                      UIImageOrientation orientation,
                                                      NSDictionary * _Nullable info) {
         
         [XYExtentUtil executeMainForSafe:^{
             @XYStrongObj(self)
             if (imageData) {
                 self.status = XYAssetCloudStatusDownloadedSucc;
                 !self.completionHandler?:self.completionHandler(self);
             }else{
                 self.status = [info[PHImageCancelledKey] boolValue] ? XYAssetCloudStatusDownloadedCancel:XYAssetCloudStatusDownloadedFail;
                 !self.completionHandler?:self.completionHandler(nil);
             }
         }];
     }];
}

/// 从云上获取视频
- (void)requestVideoFromCloud {
    
     @XYWeakObj(self)
     PHVideoRequestOptions *option = [[PHVideoRequestOptions alloc]init];
     option.networkAccessAllowed = YES;
//     option.version = PHVideoRequestOptionsVersionOriginal;
//     option.deliveryMode = PHVideoRequestOptionsDeliveryModeHighQualityFormat;
     option.progressHandler = ^(double progress,
                                NSError *__nullable error,
                                BOOL *stop,
                                NSDictionary *__nullable info) {
         [XYExtentUtil executeMainForSafe:^{
             @XYStrongObj(self)
             !self.progressHandler?:self.progressHandler(progress);
         }];
     };
    
     PHImageManager * manager = [PHImageManager defaultManager];
     _requestId = [manager requestAVAssetForVideo:self.phasset
                                          options:option
                                    resultHandler:^(AVAsset * _Nullable asset,
                                                    AVAudioMix * _Nullable audioMix,
                                                    NSDictionary * _Nullable info) {
         
         [XYExtentUtil executeMainForSafe:^{
             @XYStrongObj(self)
             if (asset) {
                 self.status = XYAssetCloudStatusDownloadedSucc;
                 !self.completionHandler?:self.completionHandler(self);
             } else {
                 self.status = [info[PHImageCancelledKey] boolValue] ? XYAssetCloudStatusDownloadedCancel:XYAssetCloudStatusDownloadedFail;
                 !self.completionHandler?:self.completionHandler(nil);
             }
         }];
     }];
}

- (void)cancelRequestDataFromCloud {
 
    [[PHImageManager defaultManager] cancelImageRequest:_requestId];
}

- (BOOL)isEqual:(XYAssetItem *)object {
    
    if (self.phasset == nil || object.phasset == nil) {
         return false;
     }
     return self.phasset.localIdentifier.hash == object.phasset.localIdentifier.hash;
}

@end
