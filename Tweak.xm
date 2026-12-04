 #import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#include <mach-o/dyld.h>
#include <substrate.h>

// Оффсеты из дампа Stand Leo Lite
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

// --- Глобальные переменные ---
bool esp_enabled = true;
bool aimbot_enabled = false;

// --- Хуки ---
void (*orig_SetVisible)(void* instance, int camp, bool bVisible, bool forceSync);
void my_SetVisible(void* instance, int camp, bool bVisible, bool forceSync) {
    if (instance != nullptr && esp_enabled) {
        bVisible = true; 
    }
    orig_SetVisible(instance, camp, bVisible, forceSync);
}

bool (*orig_IsLocal)(void* instance);
bool my_IsLocal(void* instance) {
    if (instance != nullptr && aimbot_enabled) return true;
    return orig_IsLocal(instance);
}

// --- Интерфейс меню (UIWindow) ---
@interface BananMenu : UIWindow
@property (nonatomic, strong) UIView *menuView;
@property (nonatomic, assign) CGPoint initialTouchPoint;
@property (nonatomic, assign) CGPoint initialViewPoint;
@end

@implementation BananMenu

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.windowLevel = UIWindowLevelAlert + 1;
        self.backgroundColor = [UIColor clearColor];
        self.rootViewController = [[UIViewController alloc] init];
        self.rootViewController.view.backgroundColor = [UIColor clearColor];
        
        // Создаем окно меню
        self.menuView = [[UIView alloc] initWithFrame:CGRectMake(50, 100, 250, 200)];
        self.menuView.backgroundColor = [UIColor colorWithRed:0.1 green:0.1 blue:0.1 alpha:0.9];
        self.menuView.layer.cornerRadius = 15;
        self.menuView.layer.borderColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:1.0].CGColor; // Цвет Banana (Лайм/Желтый)
        self.menuView.layer.borderWidth = 2.0;
        
        // Заголовок
        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 10, 250, 30)];
        title.text = @"BananDlc";
        title.textColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:1.0];
        title.font = [UIFont boldSystemFontOfSize:22];
        title.textAlignment = NSTextAlignmentCenter;
        [self.menuView addSubview:title];
        
        // Переключатель WH
        UISwitch *whSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(20, 60, 50, 30)];
        whSwitch.on = esp_enabled;
        whSwitch.onTintColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:1.0];
        [whSwitch addTarget:self action:@selector(toggleWH:) forControlEvents:UIControlEventValueChanged];
        [self.menuView addSubview:whSwitch];
        
        UILabel *whLabel = [[UILabel alloc] initWithFrame:CGRectMake(80, 60, 150, 30)];
        whLabel.text = @"Wallhack";
        whLabel.textColor = [UIColor whiteColor];
        [self.menuView addSubview:whLabel];
        
        // Переключатель Aimbot
        UISwitch *aimSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(20, 110, 50, 30)];
        aimSwitch.on = aimbot_enabled;
        aimSwitch.onTintColor = [UIColor colorWithRed:0.8 green:1.0 blue:0.2 alpha:1.0];
        [aimSwitch addTarget:self action:@selector(toggleAim:) forControlEvents:UIControlEventValueChanged];
        [self.menuView addSubview:aimSwitch];
        
        UILabel *aimLabel = [[UILabel alloc] initWithFrame:CGRectMake(80, 110, 150, 30)];
        aimLabel.text = @"Aimbot (Silent)";
        aimLabel.textColor = [UIColor whiteColor];
        [self.menuView addSubview:aimLabel];
        
        // Кнопка закрытия
        UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        closeBtn.frame = CGRectMake(200, 10, 30, 30);
        [closeBtn setTitle:@"X" forState:UIControlStateNormal];
        [closeBtn setTitleColor:[UIColor redColor] forState:UIControlStateNormal];
        [closeBtn addTarget:self action:@selector(hideMenu) forControlEvents:UIControlEventTouchUpInside];
        [self.menuView addSubview:closeBtn];
        
        // Добавляем жест перетаскивания для окна
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        [self.menuView addGestureRecognizer:pan];
        
        [self.rootViewController.view addSubview:self.menuView];
    }
    return self;
}

- (void)toggleWH:(UISwitch *)sender { esp_enabled = sender.isOn; }
- (void)toggleAim:(UISwitch *)sender { aimbot_enabled = sender.isOn; }

- (void)hideMenu {
    self.hidden = YES;
}

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    CGPoint translation = [gesture translationInView:self];
    if (gesture.state == UIGestureRecognizerStateBegan) {
        self.initialTouchPoint = translation;
        self.initialViewPoint = self.menuView.center;
    } else if (gesture.state == UIGestureRecognizerStateChanged) {
        CGFloat newX = self.initialViewPoint.x + (translation.x - self.initialTouchPoint.x);
        CGFloat newY = self.initialViewPoint.y + (translation.y - self.initialTouchPoint.y);
        self.menuView.center = CGPointMake(newX, newY);
    }
}

@end

// --- Перехват 3 пальцев (двойной тап) ---
static BananMenu *menuWindow = nil;
static UITapGestureRecognizer *tripleTapGesture = nil;

__attribute__((constructor))
static void init() {
    NSLog(@"[BananDlc] Dylib loaded!");
    
    // Инициализируем окно
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        menuWindow = [[BananMenu alloc] initWithFrame:[UIScreen mainScreen].bounds];
        menuWindow.hidden = YES;
        
        // Добавляем распознаватель жестов (3 пальца, 2 тапа)
        tripleTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:[BananMenu class] action:@selector(showMenu)];
        tripleTapGesture.numberOfTouchesRequired = 3;
        tripleTapGesture.numberOfTapsRequired = 2;
        
        // Добавляем жест на главное окно игры
        UIWindow *keyWindow = [UIApplication sharedApplication].keyWindow;
        [keyWindow addGestureRecognizer:tripleTapGesture];
    });
    
    // Хуки
    uintptr_t setVisibleAddr = getRealOffset(OFF_SETVISIBLE);
    if (setVisibleAddr) MSHookFunction((void*)setVisibleAddr, (void*)my_SetVisible, (void**)&orig_SetVisible);
    
    uintptr_t isLocalAddr = getRealOffset(OFF_ISLOCAL);
    if (isLocalAddr) MSHookFunction((void*)isLocalAddr, (void*)my_IsLocal, (void**)&orig_IsLocal);
}

// Метод для показа меню (вызывается по жесту)
+ (void)showMenu {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (menuWindow) {
            menuWindow.hidden = NO;
            [menuWindow makeKeyAndVisible];
        }
    });
}

@end
