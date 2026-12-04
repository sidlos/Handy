import React, { useMemo, useState } from "react";
import { useTranslation } from "react-i18next";
import { commands } from "@/bindings";
import { SettingContainer } from "../ui/SettingContainer";
import { Select, type SelectOption } from "../ui/Select";
import { ShortcutInput } from "./ShortcutInput";
import { useSettings } from "../../hooks/useSettings";
import { useModelStore } from "../../stores/modelStore";
import {
  LANGUAGES,
  languageName,
  languagesOf,
} from "../../lib/constants/languages";

/** Binding ids of the language shortcuts; must match `LANGUAGE_SHORTCUT_IDS` in settings.rs. */
const LANGUAGE_SHORTCUT_IDS = ["transcribe_lang_1", "transcribe_lang_2"];

interface LanguageShortcutsProps {
  grouped?: boolean;
}

/**
 * One row pair per language shortcut: the language it dictates in, and the
 * shortcut that starts it. A dictation from these shortcuts never
 * auto-detects the language, so models like Canary can't translate it.
 */
export const LanguageShortcuts: React.FC<LanguageShortcutsProps> = ({
  grouped = false,
}) => {
  const { t, i18n } = useTranslation();
  const { getSetting, refreshSettings } = useSettings();
  const { currentModel, models } = useModelStore();
  const [saving, setSaving] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const pinned = getSetting("shortcut_languages") ?? {};
  const spoken = getSetting("spoken_languages");
  const supported = models.find(
    (m) => m.id === currentModel,
  )?.supported_languages;

  // The current model's languages (all of them without a model), the ones
  // they speak first.
  const options: SelectOption[] = useMemo(() => {
    const all = supported?.length ? languagesOf(supported) : LANGUAGES;
    const rank = (code: string) => {
      const i = spoken?.indexOf(code) ?? -1;
      return i < 0 ? Infinity : i;
    };
    return [...all]
      .sort((a, b) => {
        const ra = rank(a.code);
        const rb = rank(b.code);
        return ra === rb ? 0 : ra < rb ? -1 : 1;
      })
      .map((language) => ({
        value: language.code,
        label: languageName(language.code, i18n.language),
      }));
  }, [supported, spoken, i18n.language]);

  const optionFor = (code: string): SelectOption[] =>
    !code || options.some((o) => o.value === code)
      ? options
      : [...options, { value: code, label: languageName(code, i18n.language) }];

  const change = async (id: string, language: string | null) => {
    if (!language) return;
    setSaving(id);
    setError(null);
    try {
      const result = await commands.changeShortcutLanguageSetting(id, language);
      if (result.status === "error") setError(result.error);
      await refreshSettings();
    } finally {
      setSaving(null);
    }
  };

  return (
    <>
      {LANGUAGE_SHORTCUT_IDS.map((id, index) => {
        const language = pinned[id] ?? "";
        const number = index + 1;
        return (
          <React.Fragment key={id}>
            <SettingContainer
              title={t("settings.languageShortcuts.language", { number })}
              description={t("settings.languageShortcuts.languageDescription")}
              descriptionMode="tooltip"
              grouped={grouped}
              layout="horizontal"
            >
              <div className="min-w-48">
                <Select
                  value={language || null}
                  options={optionFor(language)}
                  disabled={saving === id}
                  isLoading={saving === id}
                  onChange={(value) => change(id, value)}
                />
              </div>
            </SettingContainer>
            <ShortcutInput shortcutId={id} grouped={grouped} />
          </React.Fragment>
        );
      })}
      {error && (
        <div className="px-4 py-2 text-sm text-error">
          {t("settings.languageShortcuts.saveFailed", { error })}
        </div>
      )}
    </>
  );
};
