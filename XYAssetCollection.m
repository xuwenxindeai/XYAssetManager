//
//  XYAssetModel.m
//  XYAssetManager
//
//  Created by 李响 on 2020/3/9.
//

#import "XYAssetCollection.h"
#import "XYAssetManager.h"
#import <XYExtendManager/XYExtendManager.h>

@implementation XYAssetCollection

- (void)setAssetCollection:(PHAssetCollection *)assetCollection {
    
    _assetCollection = assetCollection;
    _userInfo = [NSMutableDictionary dictionary];
    @XYWeakObj(self)
    [self fetchAllAssets:^(NSArray<XYAssetItem *> * _Nonnull assetItems) {
        @XYStrongObj(self)
        self.assetCount = assetItems.count;
        self.firstAssetItem = assetItems.firstObject;
    } ascending:NO];
}

- (void)fetchAllAssets:(void (^)(NSArray<XYAssetItem *> * _Nullable))completionHandler
             ascending:(BOOL)ascending {
    
    NSMutableArray<XYAssetItem *> *assetItems = [NSMutableArray array];
    PHFetchResult *result = [self fetchAssetsInAssetCollection:_assetCollection
                                                     ascending:ascending];
    [result enumerateObjectsUsingBlock:^(PHAsset *phasset,
                                         NSUInteger idx,
                                         BOOL * _Nonnull stop) {
        XYAssetItem * assetItem = [[XYAssetItem alloc] init];
        assetItem.phasset = phasset;
        [assetItems addObject:assetItem];
    }];
    self.assetCount = assetItems.count;
    self.firstAssetItem = assetItems.firstObject;
    !completionHandler?:completionHandler(assetItems);
}

- (void)fetchAllImageAssets:(void (^)(NSArray<XYAssetItem *> * _Nullable))completionHandler
                  ascending:(BOOL)ascending {
    
    [self filterAssets:completionHandler
             assetType:XYAssetTypeImage
             ascending:ascending];
}

- (void)fetchAllVideoAssets:(void (^)(NSArray<XYAssetItem *> * _Nullable))completionHandler
                  ascending:(BOOL)ascending {
    
    [self filterAssets:completionHandler
             assetType:XYAssetTypeVideo
             ascending:ascending];
}

- (void)filterAssets:(void (^)(NSArray<XYAssetItem *> * _Nullable))completionHandler
           assetType:(XYAssetType)assetType
           ascending:(BOOL)ascending {
    
    [self fetchAllAssets:^(NSArray<XYAssetItem *> * _Nullable assetItems) {
        NSPredicate *predicate = nil;
        switch (assetType) {
            case XYAssetTypeAll:{
                predicate = [NSPredicate predicateWithValue:YES];
            }break;
            case XYAssetTypeImage: {
                predicate = [NSPredicate predicateWithBlock:^BOOL(XYAssetItem *assetItem,
                                                                  NSDictionary<NSString *,id> * _Nullable bindings) {
                    return [assetItem isImage];
                }];
            }break;
            case XYAssetTypeVideo: {
                predicate = [NSPredicate predicateWithBlock:^BOOL(XYAssetItem *assetItem,
                                                                  NSDictionary<NSString *,id> * _Nullable bindings) {
                    return [assetItem isVideo];
                }];
            }break;
        }
        !completionHandler?:completionHandler([assetItems filteredArrayUsingPredicate:predicate]);
    } ascending:ascending];

}

/**获取图片和视频资源*/
- (PHFetchResult <PHAsset *> *)fetchAssetsInAssetCollection:(PHAssetCollection *)assetCollection
                                                  ascending:(BOOL)ascending {
    PHFetchOptions *option = [[PHFetchOptions alloc] init];
    option.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate"
                                                             ascending:ascending]];
    PHFetchResult *result = [PHAsset fetchAssetsInAssetCollection:assetCollection
                                                          options:option];
    return result;
}

@end

