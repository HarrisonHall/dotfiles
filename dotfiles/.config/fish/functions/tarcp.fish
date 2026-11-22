function tarcp --description="Copy file/directory to remote with tar"
    set -x LOCAL_DIR $argv[1]
    set -x REMOTE $argv[2]
    set -x REMOTE_DIR $argv[3]

    if not string length --quiet $LOCAL_DIR
        echo "Must specify local directory."
        exit 1
    end
    if not string length --quiet $REMOTE
        echo "Must specify remote."
        exit 1
    end
    if not string length --quiet $REMOTE_DIR
        echo "Must specify remote directory."
        exit 1
    end

    tar -cz $LOCAL_DIR | command ssh $REMOTE tar -C $REMOTE_DIR -xz

    return 0
end
