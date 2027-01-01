#include <Geode/Geode.hpp>
#include <Geode/modify/EditLevelLayer.hpp>
#include <Geode/utils/file.hpp>
#include "LevelConverter.hpp"
#include <fstream>
#include <sstream>

using namespace geode::prelude;

class $modify(SkrJSONLoaderEditLevelLayer, EditLevelLayer) {
    bool init(GJGameLevel* level) {
        if (!EditLevelLayer::init(level)) return false;

        CCMenu* menu = nullptr;
        if (auto actionsMenu = this->getChildByID("level-actions-menu")) {
            menu = typeinfo_cast<CCMenu*>(actionsMenu);
        }
        if (!menu) {
            if (auto infoMenu = this->getChildByID("info-menu")) {
                menu = typeinfo_cast<CCMenu*>(infoMenu);
            }
        }
        if (!menu) {
            menu = CCMenu::create();
            auto winSize = CCDirector::sharedDirector()->getWinSize();
            menu->setPosition({winSize.width / 2, 45.0f});
            this->addChild(menu);
        }

        auto sprite = ButtonSprite::create("Import JSON", "goldFont.fnt", "GJ_button_01.png", .8f);
        auto button = CCMenuItemSpriteExtra::create(
            sprite, this, menu_selector(SkrJSONLoaderEditLevelLayer::onImportJSON)
        );
        button->setID("skr-json-loader-import-btn"_spr);
        menu->addChild(button);
        menu->updateLayout();
        return true;
    }

    void onImportJSON(CCObject*) {
        file::FilePickOptions options;
        options.filters.push_back({"JSON files", {"json"}});

        file::pick(file::PickMode::OpenFile, options).listen(
            [this](Result<std::filesystem::path>* picked) {
                if (!picked || !*picked) {
                    FLAlertLayer::create(
                        "SkrJSONLoader",
                        "File selection was cancelled or could not be completed.",
                        "OK"
                    )->show();
                    return;
                }

                const auto path = picked->unwrap();
                std::ifstream input(path, std::ios::binary);
                if (!input.is_open()) {
                    FLAlertLayer::create(
                        "SkrJSONLoader",
                        fmt::format("Could not open JSON file:\n<cr>{}</c>", path.string()),
                        "OK"
                    )->show();
                    return;
                }

                std::stringstream buffer;
                buffer << input.rdbuf();
                input.close();

                const auto result = LevelConverter::convertJson(buffer.str());
                if (!result.success) {
                    FLAlertLayer::create(
                        "Invalid JSON",
                        fmt::format("<cr>{}</c>", result.errorMessage),
                        "OK"
                    )->show();
                    return;
                }

                if (!m_level) {
                    FLAlertLayer::create("SkrJSONLoader", "No level is selected.", "OK")->show();
                    return;
                }

                m_level->m_levelString = result.fullLevelString;

                FLAlertLayer::create(
                    "JSON imported!",
                    fmt::format(
                        "File: <cy>{}</c>\n\n"
                        "Objects imported: <cg>{}</c>\n"
                        "Triggers: <cg>{}</c>\n\n"
                        "Open the level editor to view and test the imported level.",
                        path.filename().string(),
                        result.objectCount,
                        result.triggerCount
                    ),
                    "Let's go!"
                )->show();
            }
        );
    }
};
