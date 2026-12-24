// Breeze, with the chosen place of the file manager drawn as a brush stroke in the accent color.
#include <QAbstractItemView>
#include <QCache>
#include <QElapsedTimer>
#include <QImage>
#include <QPainter>
#include <QPersistentModelIndex>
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
            auto *view = dynamic_cast<QWidget *>(painter->device());
            if (view && view->isActiveWindow()) {
                const_cast<QStyleOption *>(option)->state |= State_Active;
            }
            if (m_painted && drawStroke(option, painter, view)) {
                return;
            }
        }
        QProxyStyle::drawPrimitive(element, option, painter, widget);
    }

private:
    // The share of the stroke that is painted: it grows from right to left when another place is chosen.
    qreal painted(const QStyleOption *option, QWidget *view) const
    {
        const auto *list = view ? qobject_cast<QAbstractItemView *>(view->parentWidget()) : nullptr;
        const int duration = styleHint(SH_Widget_Animation_Duration, option, view);
        if (!list || duration <= 0) {
            return 1;
        }
        // The option does not name its place: the list does.
        const QModelIndex place = list->indexAt(option->rect.center());
        if (m_place != place) {
            m_place = place;
            m_since.start();
        }
        const qreal left = 1 - qMin(qreal(1), qreal(m_since.elapsed()) / duration);
        if (left > 0) {
            view->update(option->rect);
        }
        return 1 - left * left * left;
    }

    bool drawStroke(const QStyleOption *option, QPainter *painter, QWidget *view) const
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
        const QRect whole = option->rect.adjusted(3, 0, -3, 0);
        painter->setClipRect(QRectF(whole).adjusted(whole.width() * (1 - painted(option, view)), 0, 0, 0), Qt::IntersectClip);
        painter->drawImage(whole, *stroke);
        painter->restore();
        return true;
    }

    bool m_painted = true;
    mutable QCache<QRgb, QImage> m_strokes{4};
    mutable QPersistentModelIndex m_place;
    mutable QElapsedTimer m_since;
};

class Plugin : public QStylePlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QStyleFactoryInterface_iid FILE "style.json")

public:
    QStyle *create(const QString &) override { return new Style; }
};

#include "style.moc"
