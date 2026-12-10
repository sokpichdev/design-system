import Ionicons from '@expo/vector-icons/Ionicons';
import { useState, type ComponentProps } from 'react';
import { ScrollView, TextInput, View } from 'react-native';

import {
  DSBorderWidth,
  DSElevation,
  DSRadius,
  DSSize,
  DSSpacing,
  DSText,
  DSTypography,
  useDSColors,
  type DSColorName,
} from '@sokpichdev/design-system-react-native';

import { DSButton } from '../components/DSButton';

/** A realistic screen built only from semantic tokens – no literal colors, sizes or text styles. */
export function SampleScreen() {
  const colors = useDSColors();
  const [focused, setFocused] = useState(false);
  return (
    <ScrollView contentContainerStyle={{ paddingHorizontal: DSSpacing.screen, paddingVertical: DSSpacing.lg }}>
      <DSText variant="titleLg">Good morning, Dara</DSText>
      <DSText color="textSecondary" style={{ marginTop: DSSpacing.stackSm }}>
        Here's your account overview.
      </DSText>

      <BalanceCard />

      <View style={{ gap: DSSpacing.stackSm, marginTop: DSSpacing.section }}>
        <DSButton label="Send money" kind="primary" />
        <View style={{ flexDirection: 'row', gap: DSSpacing.inlineMd }}>
          <DSButton label="Statements" kind="secondary" />
          <DSButton label="Freeze card" kind="danger" />
        </View>
        <DSButton label="Unavailable" kind="primary" disabled />
      </View>

      <View style={{ gap: DSSpacing.stackMd, marginTop: DSSpacing.section }}>
        <Banner icon="checkmark-circle" text="Transfer completed" color="feedbackSuccess" />
        <Banner icon="warning" text="Card expires next month" color="feedbackWarning" />
        <Banner icon="close-circle" text="Payment declined" color="feedbackError" />
        <Banner icon="information-circle" text="New statement available" color="feedbackInfo" />
      </View>

      <DSText variant="label" color="textSecondary" style={{ marginTop: DSSpacing.section, marginBottom: DSSpacing.stackSm }}>
        Email
      </DSText>
      <TextInput
        placeholder="name@example.com"
        placeholderTextColor={colors.textTertiary}
        keyboardType="email-address"
        autoCapitalize="none"
        onFocus={() => setFocused(true)}
        onBlur={() => setFocused(false)}
        style={[
          DSTypography.bodyMd,
          {
            color: colors.textPrimary,
            minHeight: DSSize.buttonHeightMd,
            paddingHorizontal: DSSpacing.md,
            borderRadius: DSRadius.control,
            borderWidth: focused ? DSBorderWidth.focus : DSBorderWidth.regular,
            borderColor: focused ? colors.borderFocus : colors.borderDefault,
            backgroundColor: colors.bgPrimary,
          },
        ]}
      />
    </ScrollView>
  );
}

function BalanceCard() {
  const colors = useDSColors();
  return (
    <View
      style={[
        {
          marginTop: DSSpacing.section,
          padding: DSSpacing.lg,
          gap: DSSpacing.stackSm,
          backgroundColor: colors.bgSecondary,
          borderRadius: DSRadius.card,
          borderWidth: DSBorderWidth.hairline,
          borderColor: colors.borderSubtle,
        },
        DSElevation.md,
      ]}
    >
      <DSText variant="label" color="textSecondary">
        Available balance
      </DSText>
      <DSText variant="display">$12,480.50</DSText>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: DSSpacing.inlineMd }}>
        <Ionicons name="trending-up" size={DSSize.iconSm} color={colors.feedbackSuccess} />
        <DSText variant="bodySm" color="feedbackSuccess">
          +2.4% this month
        </DSText>
      </View>
    </View>
  );
}

function Banner({ icon, text, color }: { icon: ComponentProps<typeof Ionicons>['name']; text: string; color: DSColorName }) {
  const colors = useDSColors();
  return (
    <View
      accessibilityRole="alert"
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: DSSpacing.inlineMd,
        padding: DSSpacing.md,
        backgroundColor: colors.bgSecondary,
        borderRadius: DSRadius.control,
        borderLeftWidth: DSBorderWidth.strong * 2,
        borderLeftColor: colors[color],
      }}
    >
      <Ionicons name={icon} size={DSSize.iconMd} color={colors[color]} />
      <DSText style={{ flex: 1 }}>{text}</DSText>
    </View>
  );
}
