#import "DemoMenuView.h"

@interface DemoMenuView ()
@property (nonatomic, strong) UIButton *floatingButton;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) UISegmentedControl *tabs;
@property (nonatomic, strong) UIStackView *settingsStack;
@property (nonatomic, assign) BOOL menuVisible;
@end

@implementation DemoMenuView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];

    if (self) {
        self.backgroundColor = UIColor.clearColor;
        [self createFloatingButton];
        [self createPanel];
    }

    return self;
}

- (void)createFloatingButton {
    self.floatingButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.floatingButton.frame = CGRectMake(20, 120, 55, 55);
    self.floatingButton.backgroundColor = UIColor.systemPurpleColor;
    self.floatingButton.layer.cornerRadius = 27.5;

    [self.floatingButton setTitle:@"B" forState:UIControlStateNormal];
    [self.floatingButton setTitleColor:UIColor.whiteColor
                              forState:UIControlStateNormal];

    [self.floatingButton addTarget:self
                            action:@selector(toggleMenu)
                  forControlEvents:UIControlEventTouchUpInside];

    [self addSubview:self.floatingButton];
}

- (void)createPanel {
    self.panel = [[UIView alloc] initWithFrame:
        CGRectMake(20, 190, 300, 330)];

    self.panel.backgroundColor =
        [UIColor colorWithWhite:0.10 alpha:0.97];

    self.panel.layer.cornerRadius = 16;
    self.panel.layer.borderWidth = 1;
    self.panel.layer.borderColor =
        UIColor.systemPurpleColor.CGColor;

    UILabel *title = [[UILabel alloc] initWithFrame:
        CGRectMake(15, 12, 270, 30)];

    title.text = @"BananDlc";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:22];

    [self.panel addSubview:title];

    self.tabs = [[UISegmentedControl alloc]
        initWithItems:@[@"ESP", @"Rage", @"Settings"]];

    self.tabs.frame = CGRectMake(12, 55, 276, 35);
    self.tabs.selectedSegmentIndex = 0;

    [self.tabs addTarget:self
                  action:@selector(changeTab:)
        forControlEvents:UIControlEventValueChanged];

    [self.panel addSubview:self.tabs];

    self.settingsStack = [[UIStackView alloc] init];
    self.settingsStack.frame = CGRectMake(15, 105, 270, 210);
    self.settingsStack.axis = UILayoutConstraintAxisVertical;
    self.settingsStack.spacing = 15;

    [self.panel addSubview:self.settingsStack];

    [self addSubview:self.panel];

    [self showTab:0];
    self.panel.hidden = YES;
}

- (void)addSetting:(NSString *)name key:(NSString *)key {
    UISwitch *toggle = [[UISwitch alloc] init];

    toggle.on = [[NSUserDefaults standardUserDefaults]
                 boolForKey:key];

    toggle.accessibilityIdentifier = key;

    [toggle addTarget:self
               action:@selector(settingChanged:)
     forControlEvents:UIControlEventValueChanged];

    UILabel *label = [[UILabel alloc] init];
    label.text = name;
    label.textColor = UIColor.whiteColor;

    UIStackView *row = [[UIStackView alloc]
        initWithArrangedSubviews:@[label, toggle]];

    row.axis = UILayoutConstraintAxisHorizontal;
    row.distribution = UIStackViewDistributionEqualSpacing;

    [self.settingsStack addArrangedSubview:row];
}

- (void)showTab:(NSInteger)index {
    for (UIView *view in self.settingsStack.arrangedSubviews) {
        [self.settingsStack removeArrangedSubview:view];
        [view removeFromSuperview];
    }

    if (index == 0) {
        [self addSetting:@"ESP interface demo"
                     key:@"demo_esp"];
    } else if (index == 1) {
        [self addSetting:@"Rage interface demo"
                     key:@"demo_rage"];
    } else {
        [self addSetting:@"Remember settings"
                     key:@"demo_settings"];
    }
}

- (void)changeTab:(UISegmentedControl *)sender {
    [self showTab:sender.selectedSegmentIndex];
}

- (void)settingChanged:(UISwitch *)sender {
    [[NSUserDefaults standardUserDefaults]
        setBool:sender.isOn
        forKey:sender.accessibilityIdentifier];
}

- (void)toggleMenu {
    self.menuVisible = !self.menuVisible;
    self.panel.hidden = !self.menuVisible;
}

@end
