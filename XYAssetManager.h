//
//  XYAssetManager.h
//  XYAssetManager
//
//  Created by 李响 on 2020/3/9.
//

#import <Foundation/Foundation.h>
#import <SDWebImage/SDWebImage.h>

/**
 * 以下是公开头文件：
 * 项目直接导入<XYAssetManager/XYAssetManager.h>即可
 */
#import "XYAssetCollection.h"
#import "XYAssetItem.h"
#import "XYAssetUtils.h"

NS_ASSUME_NONNULL_BEGIN

@class XYAssetCollection, XYAssetItem;
@interface XYAssetManager : NSObject
@property(nonatomic, strong, readonly)SDMemoryCache *memoryCache;

/// 单例模式
+ (instancetype)shareInstance;

/**
 * 获取所有相册(自定义的和系统分配的相册，默认是获取@[@(PHAssetCollectionTypeSmartAlbum), @(PHAssetCollectionTypeAlbum)]类型下的所有相册，PHAssetCollectionTypeSmartAlbum是系统相册，PHAssetCollectionTypeAlbum是自定义相册)
 */
- (void)fetchAllAssetCollections:(void (^)(NSArray<XYAssetCollection *> * _Nullable assetCollection))completionHandler
                       withTypes:(NSArray<NSNumber *> * _Nullable)types;

/**
 * 获取最近项目相册(交卷相册)
 */
- (void)fetchRecentsAssetCollection:(void (^)(XYAssetCollection * _Nullable assetCollection))completionHandler;

/**
 * 获取最近项目相册里的所有资源(交卷相册)
 */
-(void)fetchRecentsAssetItems:(void (^)(NSArray<XYAssetItem *> * _Nullable assetItems))completionHandler
                withAscending:(BOOL)ascending;
-(void)fetchRecentsImageAssetItems:(void (^)(NSArray<XYAssetItem *> * _Nullable assetItems))completionHandler
                withAscending:(BOOL)ascending;
-(void)fetchRecentsVideoAssetItems:(void (^)(NSArray<XYAssetItem *> * _Nullable assetItems))completionHandler
                withAscending:(BOOL)ascending;

/**
 * 清除内存缓存资源
 */
- (void)clearMemoryCache;

@end

NS_ASSUME_NONNULL_END
