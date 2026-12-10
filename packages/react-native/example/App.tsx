import Ionicons from '@expo/vector-icons/Ionicons';
import { StatusBar } from 'expo-status-bar';
import { useEffect, useState, type ComponentProps } from 'react';
import { Linking, Pressable, View } from 'react-native';
import { initialWindowMetrics, SafeAreaProvider, useSafeAreaInsets } from 'react-native-safe-area-context';

import {
  DSBorderWidth,
  DSSize,
  DSSpacing,
  DSText,
  DSThemeProvider,
  useDSColors,
  useDSTheme,
  type DSColorOverrides,
} from '@sokpichdev/design-system-react-native';

import { ColorsScreen } from './src/screens/ColorsScreen';
import { LayoutScreen } from './src/screens/LayoutScreen';
import { SampleScreen } from './src/screens/SampleScreen';
import { TypographyScreen } from './src/screens/TypographyScreen';

/**
 * Catalog of every semantic token – the React Native twin of examples/ios and packages/flutter/example.
 *
 * Link parameters (used by scripts/screenshots-react-native.sh), e.g.
 *   exp://127.0.0.1:8081/--/?tab=colors&scheme=dark&brand=1
 *   tab = sample | colors | typography | layout · scheme = system | light | dark · brand = 0 | 1
 */
const TABS = [
  { key: 'sample', title: 'Sample', icon: 'albums-outline', Screen: SampleScreen },
  { key: 'colors', title: 'Colors', icon: 'color-palette-outline', Screen: ColorsScreen },
  { key: 'typography', title: 'Type', icon: 'text-outline', Screen: TypographyScreen },
  { key: 'layout', title: 'Layout', icon: 'grid-outline', Screen: LayoutScreen },
] as const;
type TabKey = (typeof TABS)[number]['key'];
type Scheme = 'system' | 'light' | 'dark';
type IconName = ComponentProps<typeof Ionicons>['name'];

/** Example brand palette, applied with the "Brand" toggle to show `DSThemeProvider` overrides. */
const BRAND: DSColorOverrides = {
  light: { actionPrimaryDefault: '#7C3AED', actionPrimaryPressed: '#6D28D9', textLink: '#7C3AED', borderFocus: '#7C3AED' },
  dark: { actionPrimaryDefault: '#7C3AED', actionPrimaryPressed: '#6D28D9', textLink: '#C4B5FD', borderFocus: '#A78BFA' },
};

/** Reads `?tab=…&scheme=…&brand=…` from a link. (RN's URL polyfill has no searchParams, so parse by hand.) */
function linkParams(url: string | null | undefined): Record<string, string> {
  const query = url?.split('?')[1]?.split('#')[0] ?? '';
  return Object.fromEntries(
    query.split('&').filter(Boolean).map((pair) => {
      const [k = '', v = ''] = pair.split('=');
      return [decodeURIComponent(k), decodeURIComponent(v)];
    }),
  );
}

export default function App() {
  const [scheme, setScheme] = useState<Scheme>('system');
  const [brand, setBrand] = useState(false);
  const [tab, setTab] = useState<TabKey>('sample');

  useEffect(() => {
    const apply = (url: string | null | undefined) => {
      const p = linkParams(url);
      if (TABS.some((t) => t.key === p.tab)) setTab(p.tab as TabKey);
      if (p.scheme === 'system' || p.scheme === 'light' || p.scheme === 'dark') setScheme(p.scheme);
      if (p.brand !== undefined) setBrand(p.brand === '1');
    };
    Linking.getInitialURL().then(apply, () => {});
    const sub = Linking.addEventListener('url', ({ url }) => apply(url));
    return () => sub.remove();
  }, []);

  return (
    <SafeAreaProvider initialMetrics={initialWindowMetrics}>
      <DSThemeProvider colorScheme={scheme} colors={brand ? BRAND : undefined}>
        <Catalog tab={tab} onTab={setTab} scheme={scheme} onScheme={setScheme} brand={brand} onBrand={setBrand} />
      </DSThemeProvider>
    </SafeAreaProvider>
  );
}

const NEXT_SCHEME: Record<Scheme, Scheme> = { system: 'light', light: 'dark', dark: 'system' };
const SCHEME_ICON: Record<Scheme, IconName> = { system: 'contrast-outline', light: 'sunny-outline', dark: 'moon-outline' };

function Catalog(props: {
  tab: TabKey;
  onTab: (t: TabKey) => void;
  scheme: Scheme;
  onScheme: (s: Scheme) => void;
  brand: boolean;
  onBrand: (b: boolean) => void;
}) {
  const { tab, onTab: setTab } = props;
  const { scheme: active } = useDSTheme();
  const colors = useDSColors();
  const insets = useSafeAreaInsets();
  const current = TABS.find((t) => t.key === tab) ?? TABS[0];
  const { Screen } = current;

  return (
    <View style={{ flex: 1, backgroundColor: colors.bgPrimary }}>
      <StatusBar style={active === 'dark' ? 'light' : 'dark'} />

      {/* Header */}
      <View
        style={{
          paddingTop: insets.top + DSSpacing.sm,
          paddingBottom: DSSpacing.sm,
          paddingHorizontal: DSSpacing.screen,
          flexDirection: 'row',
          alignItems: 'center',
          borderBottomWidth: DSBorderWidth.hairline,
          borderBottomColor: colors.borderSubtle,
        }}
      >
        <DSText variant="titleMd" style={{ flex: 1 }} accessibilityRole="header">
          {current.title}
        </DSText>
        <HeaderButton
          icon={props.brand ? 'color-fill' : 'color-fill-outline'}
          label={props.brand ? 'Brand colors on' : 'Brand colors off'}
          onPress={() => props.onBrand(!props.brand)}
          testID="toggle-brand"
        />
        <HeaderButton
          icon={SCHEME_ICON[props.scheme]}
          label={`Color scheme: ${props.scheme}`}
          onPress={() => props.onScheme(NEXT_SCHEME[props.scheme])}
          testID="toggle-scheme"
        />
      </View>

      <View style={{ flex: 1 }}>
        <Screen />
      </View>

      {/* Tab bar */}
      <View
        accessibilityRole="tablist"
        style={{
          flexDirection: 'row',
          paddingBottom: insets.bottom,
          backgroundColor: colors.bgSecondary,
          borderTopWidth: DSBorderWidth.hairline,
          borderTopColor: colors.borderSubtle,
        }}
      >
        {TABS.map((t) => {
          const selected = t.key === tab;
          const color = selected ? colors.actionPrimaryDefault : colors.textTertiary;
          return (
            <Pressable
              key={t.key}
              accessibilityRole="tab"
              accessibilityState={{ selected }}
              accessibilityLabel={t.title}
              testID={`tab-${t.key}`}
              onPress={() => setTab(t.key)}
              style={{ flex: 1, alignItems: 'center', minHeight: DSSize.touchTargetMin, paddingVertical: DSSpacing.xs }}
            >
              <Ionicons name={t.icon} size={DSSize.iconMd} color={color} />
              <DSText variant="caption" style={{ color }}>
                {t.title}
              </DSText>
            </Pressable>
          );
        })}
      </View>
    </View>
  );
}

function HeaderButton(props: { icon: IconName; label: string; onPress: () => void; testID: string }) {
  const colors = useDSColors();
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={props.label}
      testID={props.testID}
      onPress={props.onPress}
      hitSlop={DSSpacing.xs}
      style={{ width: DSSize.touchTargetMin, height: DSSize.touchTargetMin, alignItems: 'center', justifyContent: 'center' }}
    >
      <Ionicons name={props.icon} size={DSSize.iconMd} color={colors.actionPrimaryDefault} />
    </Pressable>
  );
}
