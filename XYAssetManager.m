//
//  XYAssetManager.m
//  XYAssetManager
//
//  Created by 李响 on 2020/3/9.
//

#import "XYAssetManager.h"
#import "NSString+XYAsset.h"
#import <Photos/Photos.h>
#import <XYExtendManager/XYExtendManager.h>

@interface XYAssetManager()
@property(nonatomic, strong)SDMemoryCache *memoryCache;
@end

@implementation XYAssetManager

+ (instancetype)shareInstance {
    static XYAssetManager *_instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [[self alloc] init];
    });
    return _instance;
}

- (instancetype)init{
    self = [super init];
    if (self) {
        /// 初始化图片内存缓存
        self.memoryCache = [[SDMemoryCache alloc] init];
        self.memoryCache.config.maxMemoryCount = 150;
        self.memoryCache.config.maxMemoryCost = 50*1024*1024;
    }
    return self;
}

- (void)fetchAllAssetCollections:(void (^)(NSArray<XYAssetCollection *> * _Nonnull))completionHandler
                       withTypes:(NSArray<NSNumber *> *)types {
   
    NSArray *assetTypes = @[
        @(PHAssetCollectionTypeSmartAlbum),
        @(PHAssetCollectionTypeAlbum)
    ];
    
    if (!types || types.count == 0) {
        types = assetTypes;
    }
    NSMutableArray<XYAssetCollection *> *assetCollections = [NSMutableArray array];
    [types enumerateObjectsUsingBlock:^(NSNumber * _Nonnull obj,
                                        NSUInteger idx,
                                        BOOL * _Nonnull stop) {
        if ([assetTypes containsObject:obj]) {
            NSArray<XYAssetCollection *> *assetCollection = [self fetchCollectionWithType:obj.integerValue];
            [assetCollections addObjectsFromArray:assetCollection];
        }
    }];
    
    !completionHandler?:completionHandler(assetCollections);
}

- (void)fetchRecentsAssetCollection:(void (^)(XYAssetCollection * _Nonnull))completionHandler {
    
    [self fetchAllAssetCollections:^(NSArray<XYAssetCollection *> * _Nonnull assetCollections) {
        !completionHandler?:completionHandler(assetCollections.firstObject);
    } withTypes:@[@(PHAssetCollectionTypeSmartAlbum)]];
 
}

-(void)fetchRecentsAssetItems:(void (^)(NSArray<XYAssetItem *> * _Nullable))completionHandler
                withAscending:(BOOL)ascending {
    
    [self fetchRecentsAssetCollection:^(XYAssetCollection * _Nonnull assetCollection) {
        [assetCollection fetchAllAssets:^(NSArray<XYAssetItem *> * _Nonnull assetItems) {
            !completionHandler?:completionHandler(assetItems);
        } ascending:ascending];
    }];
}

- (void)fetchRecentsImageAssetItems:(void (^)(NSArray<XYAssetItem *> * _Nullable))completionHandler withAscending:(BOOL)ascending {
    
    [self fetchRecentsAssetCollection:^(XYAssetCollection * _Nonnull assetCollection) {
        [assetCollection fetchAllImageAssets:^(NSArray<XYAssetItem *> * _Nonnull assetItems) {
            !completionHandler?:completionHandler(assetItems);
        } ascending:ascending];
    }];
}

- (void)fetchRecentsVideoAssetItems:(void (^)(NSArray<XYAssetItem *> * _Nullable))completionHandler withAscending:(BOOL)ascending {
    
    [self fetchRecentsAssetCollection:^(XYAssetCollection * _Nonnull assetCollection) {
        [assetCollection fetchAllVideoAssets:^(NSArray<XYAssetItem *> * _Nonnull assetItems) {
            !completionHandler?:completionHandler(assetItems);
        } ascending:ascending];
    }];
}

- (void)clearMemoryCache {
     
    [self.memoryCache removeAllObjects];
}

/// 获取系统相册
-(NSArray<XYAssetCollection *> *)fetchCollectionWithType:(PHAssetCollectionType)type {
  
    PHFetchResult<PHAssetCollection *> *collections = [PHAssetCollection fetchAssetCollectionsWithType:type
                                                                                               subtype:PHAssetCollectionSubtypeAny options:nil];
    @XYWeakObj(self);
    NSMutableArray<XYAssetCollection *> *assetCollections = [NSMutableArray array];
    [collections enumerateObjectsUsingBlock:^(PHAssetCollection * _Nonnull collection, NSUInteger idx, BOOL * _Nonnull stop) {
        @XYStrongObj(self);
        XYAssetCollection *assetCollection = [self createAssetCollectionFrom:collection];
        if (assetCollection) {
            if (collection.assetCollectionType == PHAssetCollectionTypeAlbum && collection.assetCollectionSubtype == PHAssetCollectionSubtypeAlbumRegular) {
                assetCollection.title = collection.localizedTitle;
                [assetCollections addObject:assetCollection];
            }else{
                assetCollection.title = [collection.localizedTitle transformAblumTitle];
                if (collection.assetCollectionSubtype == PHAssetCollectionSubtypeSmartAlbumUserLibrary ||
                    collection.assetCollectionSubtype == PHAssetCollectionSubtypeSmartAlbumRecentlyAdded) {
                    [assetCollections insertObject:assetCollection atIndex:0];
                }else{
                    [assetCollections addObject:assetCollection];
                }
            }
        }
    }];
    return assetCollections;
}

- (XYAssetCollection * _Nullable)createAssetCollectionFrom:(PHAssetCollection *)aCollection  {
    
    if (![self checkValidFor:aCollection]) {
        return nil;
    }
    
    XYAssetCollection *assetCollection = [[XYAssetCollection alloc] init];
    assetCollection.assetCollection = aCollection;
    return assetCollection;
}

/// 检查有效性
- (BOOL)checkValidFor:(PHAssetCollection *)assetCollection {
   
    if (![assetCollection isKindOfClass:[PHAssetCollection class]] ||
        assetCollection.estimatedAssetCount <= 0 ||
        assetCollection.assetCollectionSubtype == PHAssetCollectionSubtypeSmartAlbumAllHidden ||
        assetCollection.assetCollectionSubtype == 215 ||
        assetCollection.assetCollectionSubtype == 212 ||
        assetCollection.assetCollectionSubtype == 204 ||
        assetCollection.assetCollectionSubtype == 1000000201) {
        return false;
    }
    return true;
}

@end


