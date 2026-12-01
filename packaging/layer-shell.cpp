#include <LayerShellQt/Window>
#include <QWindow>

extern "C" void heyclicky_configure_layer(QWindow *window, QScreen *screen)
{
    using LayerWindow = LayerShellQt::Window;
    window->setScreen(screen);
    auto *layer = LayerWindow::get(window);
    layer->setScreen(screen);
    layer->setScope(QStringLiteral("heyclicky"));
    layer->setLayer(LayerWindow::LayerOverlay);
    layer->setAnchors({LayerWindow::AnchorTop, LayerWindow::AnchorBottom,
                       LayerWindow::AnchorLeft, LayerWindow::AnchorRight});
    layer->setExclusiveZone(-1);
    layer->setKeyboardInteractivity(LayerWindow::KeyboardInteractivityNone);
    layer->setActivateOnShow(false);
}
