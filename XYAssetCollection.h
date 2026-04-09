//
//  XYAssetModel.h
//  XYAssetManager
//
//  Created by 李响 on 2020/3/9.
//

#import <Foundation/Foundation.h>
#import <Photos/Photos.h>
#import "XYAssetItem.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, XYAssetType){
    XYAssetTypeAll = 0,   /// 所有资源
    XYAssetTypeVideo,     /// 视频资源
    XYAssetTypeImage      /// 图片资源
};

@interface XYAssetCollection : NSObject

/**
 * 相册名字
 */
@property(nonatomic, strong)NSString *title;

/**
 * 相册资源 必须设置
 */
@property(nonatomic, strong)PHAssetCollection *assetCollection;

/**
 * 相册资源数量
 */
@property(nonatomic, assign)NSInteger assetCount;

/**
 * 相册第一个资源
 */
@property(nonatomic, weak)XYAssetItem *firstAssetItem;

/**
 * 额外字段 日后方便存储一些UI需要有用的数据（比如蒙层隐藏啊 展示啊等等，需要手动设置其内容，暂时没用上）
 */
@property(nonatomic, strong)NSMutableDictionary *userInfo;

/**
 * 记录当前选中状态（可用UI选中状态判断，需要的时候，手动设置）
 */
@property(nonatomic,assign, getter=isSelected)BOOL selected;

/**
 * 根据相册名获取相册下的所有phasset资源
 */
- (void)fetchAllAssets:(void(^)(NSArray<XYAssetItem *> * _Nullable assetItems))completionHandler
             ascending:(BOOL)ascending;
- (void)fetchAllImageAssets:(void (^)(NSArray<XYAssetItem *> * _Nullable assetItems))completionHandler
                  ascending:(BOOL)ascending;
- (void)fetchAllVideoAssets:(void (^)(NSArray<XYAssetItem *> * _Nullable assetItems))completionHandler
                  ascending:(BOOL)ascending;

/**
 *  将资源按类型过滤
 *  @param assetType 资源类型
 *  @param completionHandler 回调参数（过滤后的资源数据）
 */
- (void)filterAssets:(void (^)(NSArray<XYAssetItem *> * _Nullable assetItems))completionHandler
           assetType:(XYAssetType)assetType
           ascending:(BOOL)ascending;

@end

NS_ASSUME_NONNULL_END
