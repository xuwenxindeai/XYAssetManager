//
//  NSString+XYAsset.m
//  XYAssetManager
//
//  Created by Mac on 2022/3/13.
//

#import "NSString+XYAsset.h"

@implementation NSString (XYAsset)

- (NSString *)transformAblumTitle {
   
    if ([self isEqualToString:@"Slo-mo"]) {
        return @"慢动作";
    } else if ([self isEqualToString:@"Recently Added"]) {
        return @"最近添加";
    } else if ([self isEqualToString:@"Panoramas"]) {
        return @"全景照片";
    } else if ([self isEqualToString:@"Panoramas"]) {
        return @"全景照片";
    } else if ([self isEqualToString:@"Favorites"]) {
        return @"个人收藏";
    } else if ([self isEqualToString:@"Time-lapse"]) {
        return @"延时摄影";
    } else if ([self isEqualToString:@"Live Photos"]) {
        return @"实况照片";
    } else if ([self isEqualToString:@"Animated"]) {
        return @"动图";
    } else if ([self isEqualToString:@"Bursts"]) {
        return @"连拍快照";
    } else if ([self isEqualToString:@"Portrait"]) {
        return @"肖像";
    } else if ([self isEqualToString:@"Ritratti"]) {
        return @"人像";
    }else if ([self isEqualToString:@"Long Exposure"]) {
        return @"长时间曝光";
    } else if ([self isEqualToString:@"Recently Deleted"]) {
        return @"最近删除";
    } else if ([self isEqualToString:@"Videos"]) {
        return @"视频";
    } else if ([self isEqualToString:@"All Photos"]) {
        return @"所有照片";
    } else if ([self isEqualToString:@"Selfies"]) {
        return @"自拍";
    } else if ([self isEqualToString:@"Screenshots"]) {
        return @"屏幕快照";
    } else if ([self isEqualToString:@"Recents"]) {
        return @"最近項目";
    }else if ([self isEqualToString:@"My Photo Stream"]){
        return @"我的照片流";
    }
    return nil;
}

@end
