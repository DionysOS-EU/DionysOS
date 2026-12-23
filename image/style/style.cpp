// Breeze, with the chosen place of the file manager drawn as a brush stroke in the accent color.
#include <QCache>
#include <QImage>
#include <QPainter>
#include <QProxyStyle>
#include <QSettings>
#include <QStandardPaths>
#include <QStyleOption>
#include <QStylePlugin>
#include <QWidget>

class Style : public QProxyStyle
{
    Q_OBJECT

public:
    Style() : QProxyStyle(QStringLiteral("breeze")) { setObjectName(QStringLiteral("dionysos")); }

    void polish(QPalette &palette) override
    {
        QProxyStyle::polish(palette);
        // dionysos-theme applies the colors again after each choice: the time to read whether the paint is on.
        const QString config = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/dionysosrc");
        m_painted = QSettings(config, QSettings::IniFormat).value(QStringLiteral("Theme/paint"), QStringLiteral("on")) == QStringLiteral("on");
        m_strokes.clear();
    }
    using QProxyStyle::polish;

    void drawPrimitive(PrimitiveElement element, const QStyleOption *option, QPainter *painter, const QWidget *widget) const override
    {
        // The list of places is the only view that gives no widget. The others keep the plain selection of Breeze.
        if (element == PE_PanelItemViewItem && !widget && option->state & State_Selected) {
            // Qt calls the place inactive as soon as the person clicks in the folder, and its text turns dark on the stroke.
            // The list writes that text after this call, from the same option.
            const auto *view = dynamic_cast<const QWidget *>(painter->device());
            if (view && view->isActiveWindow()) {
                const_cast<QStyleOption *>(option)->state |= State_Active;
            }
            if (m_painted && drawStroke(option, painter)) {
                return;
            }
        }
        QProxyStyle::drawPrimitive(element, option, painter, widget);
    }

private:
    bool drawStroke(const QStyleOption *option, QPainter *painter) const
    {
        static const QImage gray = QImage(QStringLiteral("/usr/share/dionysos/paint/button@2x.png")).convertToFormat(QImage::Format_ARGB32);
        if (gray.isNull()) {
            return false;
        }
        const QColor accent = option->palette.color(QPalette::Highlight);
        QImage *stroke = m_strokes.object(accent.rgb());
        if (!stroke) {
            stroke = new QImage(gray);
            for (int y = 0; y < stroke->height(); ++y) {
                auto *line = reinterpret_cast<QRgb *>(stroke->scanLine(y));
                for (int x = 0; x < stroke->width(); ++x) {
                    // Middle gray gives the accent color itself, lighter and darker grays its brighter and deeper marks.
                    const int shade = (qGray(line[x]) - 128) / 3;
                    line[x] = qRgba(qBound(0, accent.red() + shade, 255), qBound(0, accent.green() + shade, 255),
                                    qBound(0, accent.blue() + shade, 255), qAlpha(line[x]));
                }
            }
            m_strokes.insert(accent.rgb(), stroke);
        }
        painter->save();
        painter->setRenderHint(QPainter::SmoothPixmapTransform);
        // Behind other windows the text turns dark: a light wash keeps it readable.
        if (!(option->state & State_Active)) {
            painter->setOpacity(0.3);
        }
        painter->drawImage(option->rect.adjusted(3, 0, -3, 0), *stroke);
        painter->restore();
        return true;
    }

    bool m_painted = true;
    mutable QCache<QRgb, QImage> m_strokes{4};
};

class Plugin : public QStylePlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QStyleFactoryInterface_iid FILE "style.json")

public:
    QStyle *create(const QString &) override { return new Style; }
};

#include "style.moc"
