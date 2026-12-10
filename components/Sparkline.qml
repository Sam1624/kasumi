import QtQuick
import qs.theme

// values: array of numbers; maxValue <= 0 means auto-scale.
Canvas {
    id: chart

    property var values: []
    property real maxValue: 1
    property int capacity: 60
    property color lineColor: Theme.accent
    property real lineWidth: 2
    property real fillOpacity: 0.28

    onValuesChanged: requestPaint()
    onLineColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const v = values || [];
        if (v.length < 2 || width <= 0 || height <= 0)
            return;

        let max = maxValue;
        if (max <= 0) {
            max = 0;
            for (let i = 0; i < v.length; i++)
                max = Math.max(max, v[i]);
            max = max > 0 ? max * 1.15 : 1;
        }

        const step = width / Math.max(1, capacity - 1);
        const x0 = width - (v.length - 1) * step;
        const pad = lineWidth;
        const y = val => pad + (height - pad * 2) * (1 - Math.max(0, Math.min(1, val / max)));

        ctx.beginPath();
        ctx.moveTo(x0, y(v[0]));
        for (let i = 1; i < v.length; i++) {
            const xp = x0 + (i - 1) * step, xc = x0 + i * step;
            const xm = (xp + xc) / 2;
            ctx.quadraticCurveTo(xp, y(v[i - 1]), xm, (y(v[i - 1]) + y(v[i])) / 2);
        }
        ctx.lineTo(x0 + (v.length - 1) * step, y(v[v.length - 1]));

        ctx.save();
        ctx.lineTo(width, height);
        ctx.lineTo(x0, height);
        ctx.closePath();
        const grad = ctx.createLinearGradient(0, 0, 0, height);
        grad.addColorStop(0, Qt.alpha(lineColor, fillOpacity));
        grad.addColorStop(1, Qt.alpha(lineColor, 0));
        ctx.fillStyle = grad;
        ctx.fill();
        ctx.restore();

        ctx.beginPath();
        ctx.moveTo(x0, y(v[0]));
        for (let j = 1; j < v.length; j++) {
            const xp2 = x0 + (j - 1) * step, xc2 = x0 + j * step;
            ctx.quadraticCurveTo(xp2, y(v[j - 1]), (xp2 + xc2) / 2, (y(v[j - 1]) + y(v[j])) / 2);
        }
        ctx.lineTo(x0 + (v.length - 1) * step, y(v[v.length - 1]));
        ctx.lineWidth = lineWidth;
        ctx.lineJoin = "round";
        ctx.lineCap = "round";
        ctx.strokeStyle = lineColor;
        ctx.stroke();
    }
}
