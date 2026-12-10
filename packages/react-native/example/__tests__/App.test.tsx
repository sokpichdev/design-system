import { fireEvent, render, screen } from '@testing-library/react-native';
import { StyleSheet } from 'react-native';

import { DSColors } from '@sokpichdev/design-system-react-native';

import App from '../App';

jest.mock('react-native-safe-area-context', () => require('react-native-safe-area-context/jest/mock').default);

const BRAND_PRIMARY = '#7C3AED';

describe('catalog', () => {
  it('renders every tab', async () => {
    await render(<App />);
    expect(screen.getByText('Good morning, Dara')).toBeTruthy();

    await fireEvent.press(screen.getByTestId('tab-colors'));
    expect(screen.getByText('bgPrimary')).toBeTruthy();

    await fireEvent.press(screen.getByTestId('tab-typography'));
    expect(screen.getByText(/bodyMd · 16\/24/)).toBeTruthy();

    await fireEvent.press(screen.getByTestId('tab-layout'));
    expect(screen.getByText('Elevation')).toBeTruthy();
  });

  it('brand toggle overrides colors through DSThemeProvider', async () => {
    await render(<App />);
    const button = () => screen.getByRole('button', { name: 'Send money' });
    expect(StyleSheet.flatten(button().props.style).backgroundColor).toBe(DSColors.light.actionPrimaryDefault);

    await fireEvent.press(screen.getByTestId('toggle-brand'));
    expect(StyleSheet.flatten(button().props.style).backgroundColor).toBe(BRAND_PRIMARY);
  });

  it('scheme toggle cycles system -> light -> dark', async () => {
    await render(<App />);
    await fireEvent.press(screen.getByTestId('toggle-scheme')); // light
    await fireEvent.press(screen.getByTestId('toggle-scheme')); // dark
    await fireEvent.press(screen.getByTestId('tab-colors'));
    expect(screen.getByText('Active: dark')).toBeTruthy();
  });
});
