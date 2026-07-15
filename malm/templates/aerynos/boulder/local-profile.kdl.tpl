{{boulder-profile-name:text}} {
    repositories {
        {{upstream-name:text}} {
            description "{{upstream-description:text}}"
            base-uri "{{upstream-base-uri:text}}"
            channel "{{upstream-channel:text}}"
            version "{{upstream-version:text}}"
            arch "{{arch:text}}"
            priority {{upstream-priority:int}}
        }

        {{local-name:text}} {
            description "{{local-description:text}}"
            uri "file://{{local-repo-index:text}}"
            priority {{local-priority:int}}
        }
    }
}
