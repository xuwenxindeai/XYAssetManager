//
//  XYAssetItem.h
//  XYAssetManager
//
//  Created by 李响 on 2020/3/9.
//

#import <UIKit/UIKit.h>
#import <Photos/Photos.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, XYAssetImageType) {
    XYAssetImageTypeThumbnail = 0,  /// 缩略图
    XYAssetImageTypeMiddle,         /// 中等图
    XYAssetImageTypeOrigin          /// 原图
};

typedef NS_ENUM(NSInteger, XYAssetCloudStatus) {
    XYAssetCloudStatusNone = 0,          /// 默认
    XYAssetCloudStatusDownloading,       /// 在云正在下载
    XYAssetCloudStatusDownloadedSucc,    /// 在云下载完毕
    XYAssetCloudStatusDownloadedFail,    /// 在云下载失败
    XYAssetCloudStatusDownloadedCancel   /// 在云下载取消
};

@class XYAssetItem;

@interface XYAssetItem : NSObject

/**
 * phasset资源数据
 */
@property(nonatomic, strong)PHAsset *phasset;

/**
 * 是否云下载状态
 */
@property(nonatomic, assign)XYAssetCloudStatus status;

/**
 * 额外字段 日后方便存储一些UI需要有用的数据（比如蒙层隐藏啊 展示啊等等，需要手动设置其内容，暂时没用上）
 */
@property(nonatomic, strong)NSMutableDictionary *userInfo;

/**
 * 当前资源被选中的次数(需要的时候，手动设置）
 */
@property(nonatomic, assign)NSInteger number;

/**
 * 记录当前选中状态（可用UI选中状态判断，需要的时候，手动设置）
 */
@property(nonatomic,assign, getter=isSelected)BOOL selected;

/**
 *  获取资源图片 XYAssetImageType == XYAssetImageTypeThumbnai
 *  使用SDwebimage做了图片异步解码和图片内存缓存机制，让数据显示UI更流畅 更快捷
 *  其他类型XYAssetImageTypeMiddle XYAssetImageTypeOrigin只做了图片异步解码
 *  @param type 资源类型
 */
- (void)fetchImage:(XYAssetImageType)type
           handler:(void(^ _Nullable)(UIImage * _Nullable image))completionHandler;

/**
 *  获取缩略图，使用SDwebimage做了图片异步解码和图片内存缓存机制
 */
- (void)fetchImageWithThumbnail:(void(^ _Nullable)(UIImage * _Nullable image))completionHandler;

/**
 *  获取视频url和data
 */
- (void)fetchVideoWithData:(void(^ _Nullable)(NSData * _Nullable data, NSURL * _Nullable url))completionHandler;
- (void)fetchVideoWithAvUrlAsset:(void(^ _Nullable)(AVURLAsset * _Nullable urlAsset))completionHandler;

/**
 *  判断资源是否为视频
 */
- (BOOL)isVideo;

/**
 *  判断资源是否为图片
 */
- (BOOL)isImage;

/**
 *  同步检查资源是否在云上
 */
- (BOOL)checkAssetInCloud;

/**
 *  获取云cloud asset资源
 *  @param progressHandler 进度回调
 *  @param completionHandler 完成回调
 */
- (void)requestCloudData:(void(^ _Nullable)(double progress))progressHandler
              completion:(void(^ _Nullable)(XYAssetItem *assetItem))completionHandler;

/**
 *  取消云下载任务
 */
- (void)cancelRequestDataFromCloud;

/**
 *  重写判断两个对象是否相等
 *  @param object 传进来的对象
 */
- (BOOL)isEqual:(XYAssetItem * _Nullable)object;

@end

NS_ASSUME_NONNULL_END
