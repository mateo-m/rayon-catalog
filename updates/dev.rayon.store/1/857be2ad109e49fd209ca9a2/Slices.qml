import QtQuick 2.15

// Runs long work in short slices, so keys are answered in between.
Timer {
    id: root
    property var work: null
    property var done
    property var failed
    interval: 1
    repeat: true
    running: !!work
    function run(steps, onDone, onFailed) {
        done=onDone
        failed=onFailed
        work=steps
    }
    function cancel() { work=null }
    onTriggered: {
        var limit=Date.now()+40, step
        try {
            do step=work.next()
            while (!step.done && Date.now()<limit)
        } catch(e) {
            work=null
            failed()
            return
        }
        if (!step.done) return
        work=null
        done(step.value)
    }
}
