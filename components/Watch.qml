import QtQuick

// Keeps a service with a `watchers` counter active while `when` is true.
// Several widgets can hold the same service independently.
QtObject {
    id: root

    property QtObject target: null
    property bool when: true

    property QtObject _counted: null

    function _sync() {
        const want = when && target ? target : null;
        if (want === _counted)
            return;
        if (_counted)
            _counted.watchers = Math.max(0, _counted.watchers - 1);
        if (want)
            want.watchers += 1;
        _counted = want;
    }

    onWhenChanged: _sync()
    onTargetChanged: _sync()
    Component.onCompleted: _sync()
    Component.onDestruction: {
        if (_counted)
            _counted.watchers = Math.max(0, _counted.watchers - 1);
        _counted = null;
    }
}
