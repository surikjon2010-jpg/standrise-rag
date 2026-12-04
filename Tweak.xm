#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#include <mach-o/dyld.h>
#include <substrate.h>

#define OFF_SETVISIBLE      0x5F145F8
#define OFF_ISLOCAL         0x18E576C

uintptr_t getRealOffset(uintptr_t offset) {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char* name = _dyld_get_image_name(i);
        if (name && strstr(name, "UnityFramework")) {
            return (uintptr_t)_dyld_get_image_header(i) + offset;
        }
    }
    return 0;
}

bool esp_enabled = true;
bool aimbot_enabled = false;

void (*orig_SetVisible)(void* instance, int camp, bool bVisible, bool forceSync);
void my_SetVisible(void* instance, int camp, bool bVisible, bool forceSync) {
    if (instance != nullptr && esp_enabled) bVisible = true; 
    orig_SetVisible(instance, camp, bVisible, forceSync);
}

bool (*orig_IsLocal)(void* instance);
bool my_IsLocal(void* instance) {
    if (instance != nullptr && aimbot_enabled) return true;
    return orig_IsLocal(instance);
}

// --- Меню ---
@interface MenuWindow : UIWindow
@property (nonatomic, strong) UIView *menuView;
@property (nonatomic, strong) UIButton *floatingBtn;
@end

@implementation MenuWindow
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.windowLevel = UIWindowLevelAlert + 1;
        self.backgroundColor = [UIColor clearColor];
        self.rootViewController = [[UIViewController alloc] init];
        self.rootViewController.view.backgroundColor = [UIColor clearColor];
        
        // Плавающая кнопка
        self.floatingBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        self.floatingBtn.frame = CGRectMake(20, 100, 50, 50);
        self.floatingBtn.backgroundColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:0.8];
        self.floatingBtn.layer.cornerRadius = 25;
        self.floatingBtn.layer.borderColor = [UIColor whiteColor].CGColor;
        self.floatingBtn.layer.borderWidth = 2.0;
        [self.floatingBtn setTitle:@"B" forState:UIControlStateNormal];
        [self.floatingBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        self.floatingBtn.titleLabel.font = [UIFont boldSystemFontOfSize:24];
        [self.floatingBtn addTarget:self action:@selector(showMenu) forControlEvents:UIControlEventTouchUpInside];
        
        // Жест перетаскивания кнопки
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        [self.floatingBtn addGestureRecognizer:pan];
        
        [self.rootViewController.view addSubview:self.floatingBtn];
        
        // Само меню (скрыто по умолчанию)
        self.menuView = [[UIView alloc] initWithFrame:CGRectMake(50, 100, 250, 200)];
        self.menuView.backgroundColor = [UIColor colorWithRed:0.1 green:0.1 blue:0.1 alpha:0.95];
        self.menuView.layer.cornerRadius = 15;
        self.menuView.layer.borderColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:1.0].CGColor;
        self.menuView.layer.borderWidth = 2.0;
        self.menuView.hidden = YES;
        
        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 10, 250, 30)];
        title.text = @"BananDlc";
        title.textColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:1.0];
        title.font = [UIFont boldSystemFontOfSize:22];
        title.textAlignment = NSTextAlignmentCenter;
        [self.menuView addSubview:title];
        
        UISwitch *whSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(20, 60, 50, 30)];
        whSwitch.on = esp_enabled;
        whSwitch.onTintColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:1.0];
        [whSwitch addTarget:self action:@selector(toggleWH:) forControlEvents:UIControlEventValueChanged];
        [self.menuView addSubview:whSwitch];
        
        UILabel *whLabel = [[UILabel alloc] initWithFrame:CGRectMake(80, 60, 150, 30)];
        whLabel.text = @"Wallhack";
        whLabel.textColor = [UIColor whiteColor];
        [self.menuView addSubview:whLabel];
        
        UISwitch *aimSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(20, 110, 50, 30)];
        aimSwitch.on = aimbot_enabled;
        aimSwitch.onTintColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:1.0];
        [aimSwitch addTarget:self action:@selector(toggleAim:) forControlEvents:UIControlEventValueChanged];
        [self.menuView addSubview:aimSwitch];
        
        UILabel *aimLabel = [[UILabel alloc] initWithFrame:CGRectMake(80, 110, 150, 30)];
        aimLabel.text = @"Aimbot";
        aimLabel.textColor = [UIColor whiteColor];
        [self.menuView addSubview:aimLabel];
        
        UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        closeBtn.frame = CGRectMake(200, 10, 30, 30);
        [closeBtn setTitle:@"X" forState:UIControlStateNormal];
        [closeBtn setTitleColor:[UIColor redColor] forState:UIControlStateNormal];
        [closeBtn addTarget:self action:@selector(hideMenu) forControlEvents:UIControlEventTouchUpInside];
        [self.menuView addSubview:closeBtn];
        
        [self.rootViewController.view addSubview:self.menuView];
    }
    return self;
}

- (void)showMenu { self.menuView.hidden = NO; }
- (void)hideMenu { self.menuView.hidden = YES; }
- (void)toggleWH:(UISwitch *)sender { esp_enabled = sender.isOn; }
- (void)toggleAim:(UISwitch *)sender { aimbot_enabled = sender.isOn; }

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    CGPoint translation = [gesture translationInView:self];
    gesture.view.center = CGPointMake(gesture.view.center.x + translation.x, gesture.view.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:self];
}
@end

__attribute__((constructor))
static void init() {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        MenuWindow *menuWindow = [[MenuWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        [menuWindow makeKeyAndVisible];
    });
    
    uintptr_t setVisibleAddr = getRealOffset(OFF_SETVISIBLE);
    if (setVisibleAddr) MSHookFunction((void*)setVisibleAddr, (void*)my_SetVisible, (void**)&orig_SetVisible);
    
    uintptr_t isLocalAddr = getRealOffset(OFF_ISLOCAL);
    if (isLocalAddr) MSHookFunction((void*)isLocalAddr, (void*)my_IsLocal, (void**)&orig_IsLocal);
}
