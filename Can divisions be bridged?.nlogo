extensions [csv]
breed [humats humat]
undirected-link-breed [connections connection]  ; connections among citizens

globals [
  ;global variables
  community-population
  against-or-for-change
  less-or-more-vocal
  self-assertiveness
  norm-influence
  num-agents
  num-groups
  strength-variation      ; Variation in strength, controls movement reinforcement
  ;for output
  A-supporters
  B-supporters
  AB-supporters
  A-value+       ; opponents with satisfaction
  A-value-       ; opponents with dissatisfaction
  A-value
  B-value+
  B-value-
  B-value
  AB-value+
  AB-value-
  AB-value
  polarisation-index
  avg-difference
  consensus-index
  division-group
  satisfaction-overall
  consistency
  avg-opinion
]

connections-own [
  con-strength    ; connection-strength
]

humats-own [
  behaviour
  ses                     ; socio-economic status, the less-or-more-vocalful, for now random < 0 ; 1 > the higher,
  group-id
  assertiveness
  conformity

  experiential-importance ;variables calculated for all BAs;
  social-importance
  values-importance
  experiential-satisfaction-A
  social-satisfaction-A
  values-satisfaction-A
  experiential-satisfaction-B
  social-satisfaction-B
  values-satisfaction-B

  experiential-evaluation-A ; evaluation of A (behavioural alternative i) with respect to experiential group of needs for HUMAT j <-1;1>
  social-evaluation-A       ; evaluation of A (behavioural alternative i) with respect to social group of needs for HUMAT j <-1;1>
  values-evaluation-A       ; evaluation of A (behavioural alternative i) with respect to values for HUMAT j <-1;1>
  experiential-evaluation-B ; evaluation of B (behavioural alternative ~i) with respect to experiential group of needs for HUMAT j <-1;1>
  social-evaluation-B       ; evaluation of B (behavioural alternative ~i) with respect to social group of needs for HUMAT j <-1;1>
  values-evaluation-B       ; evaluation of B (behavioural alternative ~i) with respect to values for HUMAT j <-1;1>

  evaluations-list-A
  evaluations-list-B
  evaluations-A
  evaluations-B
  satisfaction-A
  satisfaction-B

  satisfaction              ; the satisfaction of the decision
  support                   ; the degree of the support, non-social evaluation
  opinion                   ; individual-opinion

  satisfying-A              ; the sum of satisfying evaluations of A over three groups of needs <0;1,5>
  satisfying-B              ; the sum of satisfying evaluations of B over three groups of needs <0;1,5>
  dissatisfying-A           ; the sum of dissatisfying evaluations of A <0;1,5>
  dissatisfying-B           ; the sum of dissatisfying evaluations of B over three groups of needs <0;1,5>

  dissonance-A              ; the level of cognitive dissonance a behavioural alternative i (A) evokes in HUMAT j at time tn [Dij tn] <0;1>
  dissonance-B              ; the level of cognitive dissonance a behavioural alternative i (B) evokes in HUMAT j at time tn [Dij tn] <0;1>
  dissonance-tolerance      ; DT, individual difference in tolerating dissonances before they evoke dissonance reduction strategies [Tj] normal trunc distribution with mean = 0.5, sd = 0.14 trunc to values <0;1>, this is the threshold determining if a reduction strategy is forgetting/distraction or if action has to be taken
  dissonance-strength-A     ; individually perceived strength of cognitive dissonance a behavioural alternative i (A) evokes in HUMAT j at time tn [Fij tn]; F because it's a fraction of maximum dissonance HUMAT j can possibly experience <0;1>
  dissonance-strength-B     ; individually perceived strength of cognitive dissonance a behavioural alternative i (B) evokes in HUMAT j at time tn [Fij tn]; F because it's a fraction of maximum dissonance HUMAT j can possibly experience <0;1>
  dissonance-strength       ; individually perceived strength of cognitive dissonance a chosen behavioural alternative evokes in HUMAT j at time tn [Fij tn]; either dissonance-strenght-A or dissonance-strength-B, depending on chosen behavioural alternative

  experiential-dilemma?     ; the existence of an experiential dilemma e a chosen behavioural alternative i evokes in HUMAT j at time tn [Dije tn = {0,1}, where 0 donotes no dilemma and 1 denotes existence of dilemma]
  social-dilemma?           ; the existence of an social dilemma s a chosen behavioural alternative i evokes in HUMAT j at time tn [Dije tn = {0,1}, where 0 donotes no dilemma and 1 denotes existence of dilemma]
  values-dilemma?           ; the existence of an values dilemma v a chosen behavioural alternative i evokes in HUMAT j at time tn [Dije tn = {0,1}, where 0 donotes no dilemma and 1 denotes existence of dilemma]

  attributes-list           ; the list contains individual properties
  alter-representation-list
  inquired-humat            ; the list belongs to ego and contains information about the alter who the ego inquires with
  signaling-humat           ; the list belongs to a signaled alter and contains information about the ego who is signaling
  inquiring?                ; boolean positive [1] if the ego is inquiring at a given tick
  inquired?
  signaling?                ; boolean positive [1] if the ego is signaling at a given tick
  signaled?
]

;;;;;;;;;;;;;;;;;;
;;; Procedures ;;;
;;;;;;;;;;;;;;;;;;
to setup
  clear-all
  reset-ticks
  resize-world 0 200 0 200
  ask patches [set pcolor white]
  set community-population (csv:from-file "Community characteristics2.csv" ";")
  set num-groups 2
  set community-population sublist community-population 0 num-groups

  create-agents
  ask humats [
    if show-labels?
       [set label group-id
        set label-color black
        ]
     ]
end

to create-agents
 ;random-seed 10                       ;; make the random process determined
 foreach community-population
  [ row ->
    create-humats item 1 row            ;; num-Agent sthe number of the group
     [ set group-id item 0 row
       set num-agents item 1 row

       set against-or-for-change item 2 row
       set less-or-more-vocal item 3 row
       set self-assertiveness item 4 row
       set norm-influence item 5 row

       set assertiveness random-normal-trunc self-assertiveness 0.5 0 1
       set conformity random-normal-trunc norm-influence 0.5 0 1

       setxy random-normal-trunc (against-or-for-change * (world-width - 1)) 20 50 150 random-normal-trunc (less-or-more-vocal * (world-height - 1)) 20 50 150 ; adjust mean and standard deviation as needed
       set dissonance-tolerance 0                                ;random-normal-trunc 0.5 0.14 0 1
       set ses random-normal-trunc less-or-more-vocal 0.5 0 1
       set size 4 * (less-or-more-vocal + 2)
       set inquired? 0
       set signaled? 0
       set-noun-social-need      ; set-up noun social need
       set label who
       set label black
     ]
 ]
   set-intra-networks            ; links within the same group
 ask humats [ evaluate-satisfaction-support
  ]
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Needs-and-satisfactions ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
to set-noun-social-need
  set experiential-importance random-normal-trunc 0.5 0.5 0 1  ; std. 0.14 allows the small truncation
  set values-importance random-normal-trunc 0.5 0.5 0 1
  set social-importance random-normal-trunc 0.5 0.5 0 1

  ;;;Either opposing or supporting,eg. A opposing the plan, B supporting the plan
   ifelse random-float 1 > against-or-for-change
      [ set experiential-satisfaction-A random-normal-trunc 1 0.5 -1 1      ; A opposing the plan
        set values-satisfaction-A random-normal-trunc 1 0.5 -1 1
        set experiential-satisfaction-B random-normal-trunc -1 0.5 -1 1
        set values-satisfaction-B random-normal-trunc -1 0.5 -1 1
      ]
      [ set experiential-satisfaction-A random-normal-trunc -1 0.5 -1 1
        set values-satisfaction-A random-normal-trunc -1 0.5 -1 1
        set experiential-satisfaction-B random-normal-trunc 1 0.5 -1 1      ; B supporting the plan
        set values-satisfaction-B random-normal-trunc 1 0.5 -1 1
          ]
  ;let importance-all experiential-importance + values-importance + social-importance
  set experiential-evaluation-A experiential-importance * experiential-satisfaction-A
  set values-evaluation-A values-importance * values-satisfaction-A
  set experiential-evaluation-B experiential-importance * experiential-satisfaction-B
  set values-evaluation-B values-importance * values-satisfaction-B

  set evaluations-list-A (list (experiential-evaluation-A) (values-evaluation-A))
  set evaluations-list-B (list (experiential-evaluation-B) (values-evaluation-B))
  set evaluations-A precision (mean evaluations-list-A) 4
  set evaluations-B precision (mean evaluations-list-B) 4

  ;;initial opinion, chosen of the basis of experiential needs and values; if similar eveluation from both BAs, choose randomly
  ifelse evaluations-A < evaluations-B
    [ set behaviour "B" ]
    [ set behaviour "A" ]

end

to evaluate-satisfaction-support
  if behaviour = "A"   ;;oppose the plan
    [ set color magenta
      set dissonance-strength dissonance-strength-A
      set satisfaction satisfaction-A
     ]

  if behaviour = "B"    ;;support the plan
     [set color green
      set dissonance-strength dissonance-strength-B
      set satisfaction satisfaction-B
      ]

  let base-shape word "" group-id
  ifelse abs satisfaction <= 0.1
   [ set shape word "neutral " base-shape ]
   [ ifelse satisfaction > 0.1
     [ set shape word "smile " base-shape ]
     [ set shape word "sad " base-shape ]
    ]
end

;;;;;;;;;;;;;;;;;;;;;;;
;;; Social networks ;;;
;;;;;;;;;;;;;;;;;;;;;;;
to set-intra-networks
  if num-agents <= 1 [ stop ]      ; Only proceed if there is more than one agent
  ask humats [
    let my-group group-id
    let group-mates other humats with [group-id = my-group]
    let num-mates count group-mates

    let avg-connections 5
    if num-mates < 5 [  set avg-connections 0.3 * num-mates ]     ; Adjust avg-connections if group is small

    create-connections-with n-of (round avg-connections) group-mates
  ]; Ensure each agent has at least one connection

  ; Set properties of all created connections
  ask connections [
    set color 7
    set con-strength 1
    set hidden? not show-links?
  ]
end

to setup-community
  ask humats [
    let my-group group-id
    let external-mates other humats with [group-id != my-group]
    let mate-count count external-mates
    let avg-out-connections 2

    ;; Adjust average connections if there are few external mates
    if mate-count < 5 [ set avg-out-connections mate-count]

    ;; Create connections with selected external mates
    create-connections-with n-of (round avg-out-connections) external-mates [
      set color 7
      set shape "inter-groups"
      set con-strength 1
      set hidden? not show-links?
    ]
  ]
  ;; Update social satisfaction after network formation
  set-social-satisfactions
end

to set-social-satisfactions ;humats add the social satisfaction to the calculation of satisfactions from various behavioural alternatives
  ask humats [
    set-update-self-attributes
    set-update-alter-representations
    update-social-cognition
 ]
end

to set-update-self-attributes
   set attributes-list (list
    [who] of self                              ;item 0 who
    [behaviour] of self                        ;item 1 behaviour ; to do: as known for observable and as guessed for non-observable behaviours
    [experiential-importance] of self          ;item 2
    [social-importance] of self                ;item 3
    [values-importance] of self                ;item 4
    [experiential-satisfaction-A] of self      ;item 5
    [social-satisfaction-A] of self            ;item 6
    [values-satisfaction-A] of self            ;item 7
    [experiential-satisfaction-B] of self      ;item 8
    [social-satisfaction-B] of self            ;item 9
    [values-satisfaction-B] of self            ;item 10
    )
end

to set-update-alter-representations
 let working-list n-values 5 [0]
 set alter-representation-list []

 ifelse count connection-neighbors = 0
  [ set alter-representation-list lput (n-values 15 [0]) alter-representation-list ]
  [ foreach sort connection-neighbors [ x ->
      let working-list1 (list
        [who] of x                              ;item 0 who
        inquired?                               ;item 1 inquired? 0 for not inquired with, 1 for inquired with already
        signaled?                               ;item 2 signaled? 0 for not signaled to, 1 for signaled to already
        [behaviour] of x                        ;item 3 behaviour ; to do: as known for observable and as guessed for non-observable behaviours
        same? behaviour [behaviour] of x     ;item 4 1 for same behaviour; 0 for different behaviour ; used for inquiring
        ifelse-value (same? behaviour [behaviour] of x  = 1) [0] [1] ; item 5  1 for different behavior, used for signaling
        )

     ;if inquiring? = 1     ;;defaut or inquiring? = 1
        set working-list ( list
          need-similarity experiential-evaluation-A [experiential-evaluation-A] of x  experiential-importance [experiential-importance] of x  ;item 0 similarity-A-experiential-importance
          need-similarity values-evaluation-A [values-evaluation-A] of x  values-importance [values-importance] of x                            ;item 1 simiarity-A-values-importance
          need-similarity experiential-evaluation-B [experiential-evaluation-B] of x  experiential-importance [experiential-importance] of x  ;item 2 similarity-B-experiential-importance - similarity between the importance of needs; only > 0 if the given BA satisfies that group of needs in a similar direction for the alter and for the ego
          need-similarity values-evaluation-B [values-evaluation-B] of x  values-importance [values-importance] of x                            ;item 3 similarity-B-values-importance
          relative-aspiration [ses] of x ses      ;item 4 inquiring, relative-aspiration-influenced-ego - relative social appeal/status (aspiration characteristic)
      )

      if signaling? = 1     ;;for signaling
        [ set working-list ( list
          need-similarity [experiential-evaluation-A] of x experiential-evaluation-A [experiential-importance] of x experiential-importance
          need-similarity [values-evaluation-A] of x values-evaluation-A  [values-importance] of x values-importance
          need-similarity [experiential-evaluation-B] of x experiential-evaluation-B [experiential-importance] of x experiential-importance
          need-similarity [values-evaluation-B] of x values-evaluation-B  [values-importance] of x values-importance
          relative-aspiration ses [ses] of x
          )
         ]

        let item11 (item 0 working-list * item 4 working-list)  ;item 11 persuasion-A-experiential,item 11 of the final working-list
        let item12 (item 1 working-list * item 4 working-list)  ;item 12 persuasion-A-values
        let item13 (item 2 working-list * item 4 working-list)  ;item 13 persuasion-B-experiential
        let item14 (item 3 working-list * item 4 working-list)  ;item 14 persuasion-B-values
        let item15 (item11 + item12 + item13 + item14)          ;item 15 overall-persusasion
        let item16  same? group-id [group-id] of x        ;item 16, 0 for diffent group, 1 for same group
        let working-list2 (list item11 item12 item13 item14 item15 item16)
        set working-list sentence working-list1 working-list
        set working-list sentence working-list working-list2
        set alter-representation-list lput working-list alter-representation-list
     ]
  ]
end

to update-social-cognition
   alter-similarity
   update-evaluations
   calculate-dissonance-dilemmas
end

to alter-similarity
  ;; Initialize counters
  let similar length filter [x -> item 4 x = 1] alter-representation-list
  let dissimilar length filter [x -> item 5 x = 1] alter-representation-list

  let alters count connection-neighbors
  let percent-similar ifelse-value alters > 0 [similar / alters] [0]
  let percent-dissimilar ifelse-value alters > 0 [dissimilar / alters] [0]

  ;; Set social satisfaction based on behaviour
  if behaviour = "A" [
    set social-satisfaction-A normalized-min-max percent-similar 0 1 -1 1
    set social-satisfaction-B normalized-min-max percent-dissimilar 0 1 -1 1
  ]
  if behaviour = "B" [
    set social-satisfaction-A normalized-min-max percent-dissimilar 0 1 -1 1
    set social-satisfaction-B normalized-min-max percent-similar 0 1 -1 1
  ]
end

to update-evaluations
  ;let importance-all experiential-importance + values-importance + social-importance
  set experiential-evaluation-A experiential-importance * experiential-satisfaction-A
  set values-evaluation-A values-importance  * values-satisfaction-A
  set social-evaluation-A social-importance  * social-satisfaction-A

  set experiential-evaluation-B experiential-importance  * experiential-satisfaction-B
  set values-evaluation-B values-importance  * values-satisfaction-B
  set social-evaluation-B social-importance  * social-satisfaction-B

  set evaluations-list-A (list (experiential-evaluation-A) (social-evaluation-A) (values-evaluation-A))
  set evaluations-list-B (list (experiential-evaluation-B) (social-evaluation-B) (values-evaluation-B))
  set evaluations-A precision (mean evaluations-list-A) 4
  set evaluations-B precision (mean evaluations-list-B) 4

  set satisfaction-A evaluations-A ;mean (list experiential-satisfaction-A values-satisfaction-A social-satisfaction-A)
  set satisfaction-B evaluations-B ;mean (list experiential-satisfaction-B values-satisfaction-B social-satisfaction-B)
  set opinion evaluations-B - evaluations-A   ;;update opinions here
end

to calculate-dissonance-dilemmas
  ; Calculate satisfying and dissatisfying for A and B
  set satisfying-A satisfying-status evaluations-list-A
  set dissatisfying-A dissatisfying-status evaluations-list-A
  set satisfying-B satisfying-status evaluations-list-B
  set dissatisfying-B dissatisfying-status evaluations-list-B

  ; Calculate dissonance for A and B
  set dissonance-A dissonance-status satisfying-A dissatisfying-A
  set dissonance-B dissonance-status satisfying-B dissatisfying-B

  ; Calculate dissonance strength for A and B
  set dissonance-strength-A max (list ((dissonance-A - dissonance-tolerance) / (1 - dissonance-tolerance)) 0)
  set dissonance-strength-B max (list ((dissonance-B - dissonance-tolerance) / (1 - dissonance-tolerance)) 0)

  ;; calculate-dilemmas
  let evals (ifelse-value (behaviour = "A")
             [(list experiential-evaluation-A social-evaluation-A values-evaluation-A)]  ; Check for dilemmas for behaviour A
             [(list experiential-evaluation-B social-evaluation-B values-evaluation-B)]  ; Check for dilemmas for behaviour B
  )

  set experiential-dilemma? check-dilemma (item 0 evals) (item 1 evals) (item 2 evals)
  set social-dilemma? check-dilemma (item 1 evals) (item 0 evals) (item 2 evals)
  set values-dilemma? check-dilemma (item 2 evals) (item 0 evals) (item 1 evals)
end

;;;;;;;;;;;;;;;;;;;;;;
;;; Go Procedures ;;;
;;;;;;;;;;;;;;;;;;;;;;;
to go
  if ticks >= time-voting [
    output-all-opinions
    stop
  ]          ; time for ending the voting process
  intervention-policy
  perform-actions                           ; update individual action / choice
  update-humats
  update-networks
  evaluation
  tick
end

to intervention-policy
  if intervention? = 1 [                      ;; Check if interventions are enabled
    if (ticks = policy-timing) [              ;; Apply intervention only at the specified timing
    ;; Determine target group for the intervention
       let target-humats nobody
       ifelse targeted? = 1 [
         let group-avg-sat []
         ;; Compute average satisfaction for each group
         foreach (range 1 (num-groups + 1)) [ gid ->
           let avg mean [satisfaction] of humats with [group-id = gid]
           set group-avg-sat lput avg group-avg-sat
          ]
          let target-GID (position (min group-avg-sat) group-avg-sat) + 1
          set target-humats turtle-set humats with [group-id = target-GID]
         ]
       [ ;; If no specific target, select all humats
         set target-humats turtle-set humats
        ]

        ;; Apply intervention strategies to the target group
        if intervention-action = "S1-Cognition improvement strategy" [
          ask target-humats [
             set self-assertiveness 0.7
             set assertiveness random-normal-trunc self-assertiveness 0.5 0 1
         ]
        ]

        if intervention-action = "S2-Social identity strategy" [
          ask target-humats [
            set norm-influence 0.7
            set conformity random-normal-trunc norm-influence 0.5 0 1
          ]
        ]

        if intervention-action = "S3-Resistance mitigation strategy" [;; reduce the satisfaction of being opposing
          ask target-humats [
            set experiential-satisfaction-A experiential-satisfaction-A - 0.5
            set values-satisfaction-A values-satisfaction-A - 0.5
            if experiential-satisfaction-A < -1 [ set experiential-satisfaction-A -1 ]
            if values-satisfaction-A < -1 [ set values-satisfaction-A -1 ]
         ]
        ]

        if intervention-action = "S4-Support strengthening strategy" [;; increase the satisfaction of being supporting
          ask target-humats [
            set experiential-satisfaction-B experiential-satisfaction-B + 0.5
            set values-satisfaction-B values-satisfaction-B + 0.5
            if experiential-satisfaction-B > 1 [ set experiential-satisfaction-B 1 ]
            if values-satisfaction-B > 1 [ set values-satisfaction-B 1 ]
         ]
        ]

        if intervention-action = "S5-Network reconstruction strategy" [
          while [count connections < 10 * count humats] [
            ask one-of target-humats [
              let target-gid [group-id] of self
              let target min-one-of other humats with [not connection-neighbor? myself and group-id != target-gid] [distance myself]
              ;let target min-one-of other humats with [not connection-neighbor? myself ] [distance myself]
              if target != nobody [
                 create-connection-with target
                 ask connection-with target [
                   set color 15
                   set con-strength 1
                  ]
                ]
              ]
            ]
         ]

        ;; Update evaluations for experiential and values dimensions
      ask target-humats [
        set-update-self-attributes
        set-update-alter-representations
        update-evaluations
       ]
      ]
    ]
end


to perform-actions
  ask humats [
    ;; Initialize behavior counts
    let sum-A count connection-neighbors with [behaviour = "A"]
    let sum-B count connection-neighbors with [behaviour = "B"]

    ;; Assertive behavior: retain current behavior
    if assertiveness >= Thre_asse and conformity <= Thre_conf [
      set behaviour behaviour
     ]

    ;; Follow norms: decide based on neighbor behavior
    if assertiveness < Thre_asse and conformity > Thre_conf [
      ifelse (sum-A >= sum-B)
        [ set behaviour "A" ]
        [ set behaviour "B" ]
      update-social-cognition
     ]

    ;; Compromise or conflict: exchange information
    if (assertiveness > Thre_asse and conformity > Thre_conf) or
       (assertiveness < Thre_asse and conformity < Thre_conf)
     [ information-exchange
       ]
  ]
end

to information-exchange
  inquire
  signal
  update-social-cognition
  comparison-needed
end

to comparison-needed           ;; Step 1: Compare overall evaluations
   ifelse further-comparison-needed? evaluations-A evaluations-B 2
    [compare-dissonances]
    [ifelse evaluations-A <= evaluations-B
        [ set behaviour "B" ]
        [ set behaviour "A" ]
     ]
end

to compare-dissonances         ;; Step 2: Compare dissonance levels
  ifelse further-comparison-needed? dissonance-A dissonance-B 2
    [ compare-experiential-needs ]
    [ ifelse dissonance-A <= dissonance-B
        [ set behaviour "A" ]
        [ set behaviour "B" ]
     ]
end

to compare-experiential-needs  ;; Step 3: Compare satisfaction on experiential needs
  ifelse further-comparison-needed?  experiential-satisfaction-A  experiential-satisfaction-B 2
    [ set behaviour behaviour] ;; choose habit, the current behavior
    [ ifelse experiential-satisfaction-A < experiential-satisfaction-B
        [ set behaviour "B" ]
        [ set behaviour "A" ]
     ]
end

to inquire  ;; EGO seeks info to reduce dissonance via own knowledge structure update
   if dissonance-strength > 0 and (values-dilemma? or experiential-dilemma?)
     [ set inquiring? 1
       set-update-self-attributes
       set-update-alter-representations

       if length alter-representation-list > 0                   ;;they have neigbours  count connection-neighbors
       [ let inquiring-list sort-list alter-representation-list 16 1 4 15
         set inquired-humat item 0 inquiring-list                ;; the humat being inquired

         ;; Determine interaction direction based on behavior similarity, same behavior move closer
         let same-behaviour? (item 4 inquired-humat = 1)
         set strength-variation (ifelse-value same-behaviour? [1] [-1])

         ;; Update EGO's need satisfactions based on influence
         set experiential-satisfaction-A new-need-satisfaction-inquiring experiential-satisfaction-A 11 5
         set values-satisfaction-A       new-need-satisfaction-inquiring values-satisfaction-A       12 7
         set experiential-satisfaction-B new-need-satisfaction-inquiring experiential-satisfaction-B 13 8
         set values-satisfaction-B       new-need-satisfaction-inquiring values-satisfaction-B       14 10

         ask connection ([who] of self) (item 0 inquired-humat) [set con-strength con-strength + strength-variation];; Strengthen or weaken the tie
         ask humat item 0 inquired-humat [
          set inquired? 1                                    ;; Inform the alter it was inquired
          set-update-alter-representations                   ;; Update the representations of the inquiring agent
        ]
      ]
    ]
end

to signal ;; EGO tries to influence ALTER by updating ALTER’s knowledge structure
    if dissonance-strength > 0 and social-dilemma?
      [ set signaling? 1

        if length alter-representation-list > 0 ;they have neigbours
         [ let signaling-list sort-list alter-representation-list 16 2 5 15
           let signaled-humat item 0 signaling-list         ; ego's representation of an alter as a temporary list

           ;;check interaction direction
           let same-behaviour? (item 4 signaled-humat = 1)
           set strength-variation (ifelse-value same-behaviour? [1] [-1])

           ask humat item 0 signaled-humat [                ; update alter's representation of ego
             set signaled? 1                                ; representing the fact that alter was signaled to
             set-update-self-attributes
             set-update-alter-representations

             ;; Update ALTER’s representation of ego (if found)
            foreach alter-representation-list [ x -> if item 0 x = [who] of myself [ set signaling-humat x ] ]
             ;; Update ALTER's satisfaction levels based on influence
             set experiential-satisfaction-A new-need-satisfaction-signaling experiential-satisfaction-A 11 5
             set values-satisfaction-A       new-need-satisfaction-signaling values-satisfaction-A       12 7
             set experiential-satisfaction-B new-need-satisfaction-signaling experiential-satisfaction-B 13 8
             set values-satisfaction-B       new-need-satisfaction-signaling values-satisfaction-B       14 10
          ]
         ;; Update signaling agent’s alter representation
         set-update-alter-representations
         ask connection ([who] of self) (item 0 signaled-humat) [set con-strength con-strength + strength-variation]
        ]
     ]
end

;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;UPDATES;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;
to update-humats
  ask humats [
    update-social-cognition
    evaluate-satisfaction-support
  ]
end

to update-networks
  ask connections [ set con-strength con-strength - 1 ]     ;; Decay all connections slightly each tick
  ;; Update color of each connection based on interaction strength and group identity
  ask humats [
    let ego-id who
    let ego-group group-id

    ask connection-neighbors [
      let alter-id who
      let alter-group [group-id] of humat alter-id

      ask connection ego-id alter-id [
        let fading (ifelse-value (same? ego-group alter-group) = 1 [ (- time-voting)] [ -1 * time-voting ])

        ;; Adjust color based on strength
        ifelse con-strength > 0
         [ set color 8.5 / e ^ (0.01 * con-strength) ]       ;; exponential decay for positive strength
         [ ifelse con-strength > fading
            [ set color 9 - 1 / e ^ (-0.01 * con-strength) ] ;; slightly fading negative strength
            [ set color 9.9 ]                                ;; weakest visible link
          ]
        ]
     ]
  ]
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;Output and Evaluation ;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
to output-all-opinions
;  file-open "individual-opinions-satisfaction2.csv"  ; Open or create the file (in CSV format)
;
;  ; Write the header (only if it's the first time writing to the file)
;;  if ticks = 0 [
;;    file-print "humat-id,asse,conf,timing,intervention,target,strategy,opinion,satisfaction"
;;  ]
;
;  ; Write the opinions of all agents
;  ask humats [
;    file-print (word  who "," Thre_asse "," Thre_conf "," policy-timing "," intervention? "," targeted? "," intervention-action "," opinion "," satisfaction)
;  ]
;
;  file-close  ; Close the file after writing
end

to evaluation
  ;; Count supporters for each behavior
  set A-supporters  count humats with [behaviour = "A"] / count humats
  set B-supporters  count humats with [behaviour = "B"] / count humats

  ;; Count satisfaction categories for each behavior
  set A-value+ count humats with [behaviour = "A" and satisfaction-A > 0.02] / count humats
  set A-value- count humats with [behaviour = "A" and satisfaction-A < -0.02] / count humats
  set A-value count humats with [behaviour = "A" and satisfaction-A <= 0.02 and satisfaction-A >= -0.02] / count humats

  set B-value+ count humats with [behaviour = "B" and satisfaction-B > 0.02] / count humats
  set B-value- count humats with [behaviour = "B" and satisfaction-B < -0.02] / count humats
  set B-value count humats with [behaviour = "B" and satisfaction-B <= 0.02 and satisfaction-B >= -0.02] / count humats

  ;; Calculate overall satisfaction
  set satisfaction-overall mean [satisfaction] of humats

  set avg-opinion mean [opinion] of humats
  let avg-positive 0
  let avg-negtive 0
  ask humats[
    set avg-positive mean [opinion] of humats with [opinion > 0]
    set avg-negtive mean [opinion] of humats with [opinion < 0]
  ]
  set avg-difference (avg-positive - avg-negtive)/ 2

  let pi-list []
  ask humats[set pi-list lput (abs (opinion - avg-opinion)) pi-list]
  set polarisation-index mean pi-list

  let sd sqrt polarisation-index
  set consensus-index 1 - sd / 1      ;;; Max standard deviation is assumed to be 1

  ;; Calculate clustering consistency
let consist-list []
ask humats [
  let act-behaviour behaviour
  let nr-neighbors count connection-neighbors

  ifelse nr-neighbors = 0
    [ set consist-list lput 0 consist-list ]
    [ let nr-same count connection-neighbors with [behaviour = act-behaviour]
      let consis-i precision (nr-same / nr-neighbors) 2
      set consist-list lput consis-i consist-list
     ]
  ]
set consistency mean consist-list

; Calculate the Difference of Groups (DG) for multiple groups
  let mean-opinion-g1 0
  let mean-opinion-g2 0
  set mean-opinion-g1 mean [opinion] of humats with [group-id = 1]
  set mean-opinion-g2 mean [opinion] of humats with [group-id = 2]

  set division-group abs (mean-opinion-g1 - mean-opinion-g2)
end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;Reporters ;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
to-report random-normal-trunc [mid dev mmin mmax]
  let result random-normal mid dev
  while [result < mmin or result > mmax]
    [set result random-normal mid dev]
  report result
end

to-report normalized-min-max [norm-variable min-old max-old min-new max-new]
  let norm min-new + (((norm-variable - min-old) * (max-new - min-new)) / (max-old - min-old))
  report precision norm 4
end

to-report satisfying-status [evaluations-list-BA]
 let satisfying-list-BA filter [i -> i > 0] evaluations-list-BA
 let satisfying-stat-BA abs sum satisfying-list-BA
 report satisfying-stat-BA
end

to-report dissatisfying-status [evaluations-list-BA]
 let dissatisfying-list-BA filter [i -> i < 0] evaluations-list-BA
 let dissatisfying-stat-BA abs sum dissatisfying-list-BA
 report dissatisfying-stat-BA
end

to-report dissonance-status [satisfying dissatisfying]
  let dissonant min (list satisfying dissatisfying)
  let consonant max (list satisfying dissatisfying)
  ifelse (dissonant + consonant) != 0
  [report (2 * dissonant) / (dissonant + consonant)]
  [report 0]
end

to-report check-dilemma [primary secondary tertiary]
  report (primary > 0 and secondary < 0 and tertiary < 0) or
         (primary <= 0 and secondary >= 0 and tertiary >= 0)
end

to-report further-comparison-needed? [comparison-dimension-A comparison-dimension-B theoretical-range]
  report abs (comparison-dimension-A - comparison-dimension-B) < 0.1 * theoretical-range
end

to-report relative-aspiration [aspiration-influencing aspiration-influenced] ; produces values <0 ; 1 >
  let rel-aspiration max (list 0 min (list 1 (0.4 + aspiration-influencing - aspiration-influenced)))
  report precision rel-aspiration 3
end

to-report same? [ego-val alter-val]
  ifelse ego-val = alter-val
  [report 1] ; 1 is the same beavior or group-id
  [report 0] ; 0 is different beavior or group-id
end

to-report sort-list [the-list prio-0 prio-1 prio-2 prio-3]
  ; Sort by four priority levels (0 = group, 1 = status, 2 = behavior, 3 = persuasion)
  let sorted sort-by [[a b] -> item prio-3 a > item prio-3 b] the-list
  set sorted sort-by [[a b] -> item prio-2 a > item prio-2 b] sorted
  set sorted sort-by [[a b] -> item prio-1 a < item prio-1 b] sorted
  set sorted sort-by [[a b] -> item prio-0 a > item prio-0 b] sorted
  report sorted
end

to-report need-similarity [need-evaluation-ego need-evaluation-alter need-importance-ego need-importance-alter ]
  let importance-difference abs (need-importance-ego - need-importance-alter)
  ifelse
  (need-evaluation-ego > 0 and need-evaluation-alter > 0) or
  (need-evaluation-ego < 0 and need-evaluation-alter < 0)
  [report (1 - importance-difference)]
  [report (0 - importance-difference)]
end

to-report new-need-satisfaction-inquiring [ego-satisfaction persuasion-index alter-index]
  let persuasion item persuasion-index inquired-humat
  let alter-satisfaction item alter-index [attributes-list] of (humat item 0 inquired-humat)

  let updated-satisfaction ego-satisfaction * (1 - persuasion) + persuasion * alter-satisfaction
  report limit-satisfaction updated-satisfaction
end

to-report new-need-satisfaction-signaling [alter-satisfaction persuasion-index ego-index]
  let persuasion item persuasion-index signaling-humat
  let ego-satisfaction item ego-index [attributes-list] of myself

  let updated-satisfaction alter-satisfaction * (1 - persuasion) + persuasion * ego-satisfaction
  report limit-satisfaction updated-satisfaction
end

to-report limit-satisfaction [value]
  report max list -1 min list 1 value
end
@#$#@#$#@
GRAPHICS-WINDOW
294
18
905
630
-1
-1
3.0
1
12
1
1
1
0
0
0
1
0
200
0
200
1
1
1
ticks
60.0

BUTTON
74
393
248
426
SETUP-COMMUNITY
setup-community
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

BUTTON
74
430
248
463
GO ONCE
go
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

MONITOR
919
121
1056
166
% OPPONENTS
precision ((count humats with [behaviour = \"A\"] / count humats )* 100) 0
17
1
11

BUTTON
73
468
249
501
GO
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

MONITOR
1066
121
1203
166
% SUPPORTERS
precision ((count humats with [behaviour = \"B\"] / count humats )* 100) 0
17
1
11

PLOT
919
194
1260
314
SUPPORTER-or-OPPONENT?
NIL
NIL
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"Opponents" 1.0 0 -5825686 true "" "plot A-supporters * 100"
"Supporters" 1.0 0 -10899396 true "" "plot B-supporters * 100"

BUTTON
75
356
248
389
SETUP-GROUP
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

PLOT
919
325
1261
485
HAPPY(+), NEUTRAL() or UNHAPPY(-)?
NIL
NIL
0.0
10.0
0.0
10.0
true
true
"" ""
PENS
"Opponents+" 1.0 0 -5825686 true "" "plot A-value+ * 100"
"Opponents-" 1.0 0 -2064490 true "" "plot A-value- * 100"
"Opponents" 1.0 0 -534828 true "" "plot A-value * 100"
"Supporters+" 1.0 0 -10899396 true "" "plot B-value+ * 100"
"Supporters-" 1.0 0 -13840069 true "" "plot B-value- * 100"
"Supporters" 1.0 0 -2754856 true "" "plot B-value * 100"

SLIDER
27
93
278
126
time-voting
time-voting
10
200
40.0
10
1
NIL
HORIZONTAL

TEXTBOX
921
99
1071
117
SIMULATION RESULT:
14
14.0
1

TEXTBOX
31
199
262
217
Policy-intervention
14
14.0
1

CHOOSER
29
295
276
340
intervention-action
intervention-action
"S1-Cognition improvement strategy" "S2-Social identity strategy" "S3-Resistance mitigation strategy" "S4-Support strengthening strategy" "S5-Network reconstruction strategy"
2

SLIDER
29
257
276
290
policy-timing
policy-timing
10
40
15.0
5
1
NIL
HORIZONTAL

TEXTBOX
920
16
1070
34
MODEL FEATURE
14
14.0
1

SWITCH
919
43
1040
76
show-links?
show-links?
0
1
-1000

SWITCH
1050
43
1170
76
show-labels?
show-labels?
1
1
-1000

SLIDER
27
132
145
165
Thre_asse
Thre_asse
0
1
0.5
0.1
1
NIL
HORIZONTAL

SLIDER
150
132
278
165
Thre_conf
Thre_conf
0
1
0.5
0.1
1
NIL
HORIZONTAL

SLIDER
28
221
156
254
Intervention?
Intervention?
0
1
1.0
1
1
NIL
HORIZONTAL

SLIDER
158
221
277
254
Targeted?
Targeted?
0
1
1.0
1
1
NIL
HORIZONTAL

PLOT
920
499
1265
628
Satisfaction & PI & DG
NIL
NIL
0.0
10.0
0.0
0.5
true
true
"" ""
PENS
"PI" 1.0 0 -13345367 true "" "plot polarisation-index"
"DG" 1.0 0 -14439633 true "" "plot division-group"
"satisfaction" 1.0 0 -16777216 true "" "plot satisfaction-overall"
"avg-difference" 1.0 0 -5298144 true "" "plot avg-difference"
"CI" 1.0 0 -7500403 true "" "plot consistency"

@#$#@#$#@
## WHAT IS IT?
This model aims to replicate the evolution of opinions and behaviours on a communal plan over time. It also aims to foster community dialogue on simulation outcomes, promoting inclusivity and engagement. Individuals (referred to as  **"agents"**), grouped based on Sinus Milieus (Groh-Samberg et al., 2023), face a binary choice: support or oppose the plan. Motivated by experiential, social, and value needs (Antosz et al., 2019), their decision is influenced by how well the plan aligns with these fundamental needs.

## HOW IT WORKS

During the model's operation, agents decide whether to support a plan, designated as the **"green hat"**, or oppose it, denoted as the **"red hat"**. Their choice between supporting or opposing is determined by a calculation that takes into account both their satisfaction with these options and the influence of social norms. Agents' satisfaction can be categorised into three dimensions based on their needs: experiential, social, and value-driven.

* Experiential need refers to your daily experience. Does the plan make your life more comfortable, and does it save money for example?

* Social need refers to your (dis)agreement with others. Do most of the people you know share your position, or are you the outlier in the group, making you an outcast?

* Value-driven need refers to important beliefs you have. For example, you may be very concerned about the environment, or you may be concerned about economic welfare.

Individual opinions remain dynamic through interactions with connected neighbours until they vote on the plan. During interactions, individuals may either convince others or may be convinced by others, and they may switch between being in favour or against the plan.


## HOW TO USE IT
To use this model, follow a four-step process. The initial three steps involve setting up the model: reset, setting the community, and setting the groups. Then, proceed to execute the model. Additional details are explained below.

### STEPS FOR IMPLEMENTATION AND ASSOCIATED COMMANDS AND PARAMETRES
To the left of the interface:

**Step 1: Reset the model**

The "RESET" completely clears all elements within the model's environment.

**Step 2: Setting the community**

During this step, establish the community based on specified characteristics. 

* **"num-groups"** determines the number of distinct groups within the simulated community, with a maximum value of 10 and a default setting of 2.

* **"time-voting"** specifies the duration for voting, setting the timeframe for model execution with a default value of 80.


**Step 3: Setting the group**

Groups have diverse properties, and agents within them vary. The model captures this diversity using two sliders for **"against-or-for-change"** and **"less-or-more-vocal"** characteristics to identify agents within groups.

* **"against-or-for-change"** reflects an agent's tendency to either maintain or change their behaviour, with values near 1 indicating openness to change and values near 0 signifying a preference for the status quo.

* **"less-or-more-vocal"** indicates an individual's vocal presence, where higher values suggest increased influence, with a value near 1 indicating strong vocal impact, while a value near 0 implies diminished vocal influence.

* **"num-agents"** allows the specification of the number of agents within a given group.

* **"ADD-AGENTS"** command enables the creation of agent groups by utilising selected parameters for "against-or-for-change," "less-or-more-vocal," and "num-agents." This combination allows the formation of diverse groups, such as a small outspoken faction in favor of a plan or a "silent majority" opposing a plan.

To form the extra group, adjust the three sliders as needed, then press the "ADD-AGENTS" button.

**Step 4: Running the model**

* **"SETUP-COMMUNITY"** command is employed to configure the entire system.

* **"GO-ONCE"** enables the model to execute for a single time step.

* **"GO"** function triggers ongoing execution of the model, enabling the generation of progress and outcomes based on the specified configurations.


### SYSTEM OUTPUT OVERVIEW
To the right of the interface:
#### MODEL FEATURE
* If the **"show-links?"** switch is on, the links between the agents become visible, showing the community structure; when the switch is off, links remain hidden.

* If **"show-labels?"** switch is on, the group ID becomes visible; when the switch is off, the group ID remains hidden.

* **"Group Information"** features an output box presenting detailed information specific to each group.

#### SIMULATION RESULTS

* The **"%OPPONENTS"** reveals the percentage of agents opposing a plan, while "%SUPPORTERS" indicates supporting agents, both evolving. 

* The **"SUPPORTERS-or-OPPONENT?"** graph depicts the temporal evolution of agent preferences between supporters (green hat) and opponents (red hat) within a specified timeframe.

* The **"HAPPY(+), NEUTRAL() or UNHAPPY(-)?"** chart gauges agent happiness based on their stance on the plan. Labels like "opponent+" signify happy opposing agents, "opponent-" indicates unhappy opposers, and "opponent" represents agents who oppose without a specific emotional state. Similarly, "supporters+", "supporters-", and "supporters" denote happiness, unhappiness, or neutrality among supporting agents.

* The **"OPINION DISTRIBUTION"** chart illustrates the evolution of the distribution of individual opinions over time.

## THINGS TO NOTICE

Emphasising the importance of maintaining static parameters during model execution, it is crucial to note that any changes to the remaining parameters should be avoided. 

Moreover, as the model operates, the connections among individuals become clearer, indicating a higher frequency of interactions. Conversely, weakened connections suggest a decrease in interaction frequency, while vanished connections signify prolonged absence of interaction.


## NETLOGO FEATURES

In this conceptual framework, the organisation of visual elements follows a designated symbolic structure:

* Individual agents are symbolised by **nodes or heads**.

* The relationships between these agents are represented by **connecting lines or edges**. "Dashed lines" signify connections between different groups, while "solid lines" depict connections within the same group.

* Distinct groups are identified by the **colour of each agent's face**.

* The specific opinions of agents are indicated by the **colour of their hats**, denoted as either "green" or "red."

* The importance of agents' vocal contributions is reflected in the **size of their representations**.

* **Facial expressions**, depicted as happy, sad, or neutral faces, convey the satisfaction, dissatisfaction, or indifference experienced by these agents.


## CREDITS AND REFERENCES

* Groh-Samberg O, Schröder T, Speer A. Social milieus and social integration. From theoretical considerations to an empirical model. KZfSS KZfSS Cologne Journal for Sociology and Social Psychology. 2023 Jul 5:1-25.

* Antosz P, Jager W, Polhill G, Salt D, Alonso-Betanzos A, Sánchez-Maroño N, Guijarro-Berdiñas B, Rodríguez A. Simulation model implementing different relevant layers of social innovation, human choice behaviour and habitual structures. SMARTEES Deliverable. 2019.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

neutral 1
false
0
Circle -2064490 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 10
false
0
Circle -1184463 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 11
false
0
Circle -10899396 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 12
false
0
Circle -5825686 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 13
false
0
Circle -2674135 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 2
false
0
Circle -13791810 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 3
false
0
Circle -955883 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 4
false
0
Circle -11221820 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 5
false
0
Circle -14835848 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 6
false
0
Circle -13345367 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 7
false
0
Circle -8630108 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 8
false
0
Circle -13840069 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

neutral 9
false
0
Circle -6459832 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Rectangle -16777216 true false 105 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sad 1
false
0
Circle -2064490 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 10
false
0
Circle -1184463 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 11
false
0
Circle -10899396 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 12
false
0
Circle -5825686 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 13
false
0
Circle -2674135 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 2
false
0
Circle -13791810 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 3
false
0
Circle -955883 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 4
false
0
Circle -11221820 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 5
false
0
Circle -14835848 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 6
false
0
Circle -13345367 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 7
false
0
Circle -8630108 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 8
false
0
Circle -13840069 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

sad 9
false
0
Circle -6459832 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 210 105 225 90 240 90 240 90 255 90 262 120 240 150 225 192 247 210 262 210 255 210 240 210 240 195 225
Polygon -7500403 true true 150 15 45 120 255 120

smile 1
false
0
Circle -2064490 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 10
false
0
Circle -1184463 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 11
false
0
Circle -10899396 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 12
false
0
Circle -5825686 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 13
false
0
Circle -2674135 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 2
false
0
Circle -13791810 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 3
false
0
Circle -955883 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 4
false
0
Circle -11221820 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 5
false
0
Circle -14835848 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 6
false
0
Circle -13345367 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 7
false
0
Circle -8630108 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 8
false
0
Circle -13840069 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

smile 9
false
0
Circle -6459832 true false 60 105 180
Circle -16777216 true false 105 150 30
Circle -16777216 true false 165 150 30
Polygon -16777216 true false 150 255 105 240 90 225 90 225 90 210 90 203 120 225 150 240 192 218 210 203 210 210 210 225 210 225 195 240
Polygon -7500403 true true 150 15 45 120 255 120

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
set layout? false
set plot? false
setup repeat 300 [ go ]
repeat 100 [ layout ]
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="experiment (type2)" repetitions="100" runMetricsEveryStep="true">
    <setup>setup
setup-community</setup>
    <go>go</go>
    <timeLimit steps="200"/>
    <metric>A-supporters</metric>
    <metric>B-supporters</metric>
    <metric>AB-supporters</metric>
    <metric>A-value+</metric>
    <metric>A-value-</metric>
    <metric>A-value</metric>
    <metric>B-value+</metric>
    <metric>B-value-</metric>
    <metric>B-value</metric>
    <metric>AB-value+</metric>
    <metric>AB-value-</metric>
    <metric>AB-value</metric>
    <metric>satisfaction-overall</metric>
    <metric>polarisation-index</metric>
    <metric>consensus-index</metric>
    <metric>consistency</metric>
    <metric>division-group</metric>
    <steppedValueSet variable="Thre_asse" first="0.1" step="0.2" last="1"/>
    <steppedValueSet variable="Thre_conf" first="0.1" step="0.2" last="1"/>
    <enumeratedValueSet variable="policy-timing">
      <value value="15"/>
      <value value="25"/>
      <value value="35"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="intervention?">
      <value value="0"/>
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="targeted?">
      <value value="0"/>
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="intervention-action">
      <value value="&quot;S1-Cognition improvement strategy&quot;"/>
      <value value="&quot;S2-Social identity strategy&quot;"/>
      <value value="&quot;S3-Resistance mitigation strategy&quot;"/>
      <value value="&quot;S4-Support strengthening strategy&quot;"/>
      <value value="&quot;S5-Network reconstruction strategy&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="experiment (opinion-test)" repetitions="10" runMetricsEveryStep="true">
    <setup>setup
setup-community</setup>
    <go>go</go>
    <timeLimit steps="200"/>
    <metric>A-supporters</metric>
    <metric>B-supporters</metric>
    <metric>AB-supporters</metric>
    <metric>A-value+</metric>
    <metric>A-value-</metric>
    <metric>A-value</metric>
    <metric>B-value+</metric>
    <metric>B-value-</metric>
    <metric>B-value</metric>
    <metric>AB-value+</metric>
    <metric>AB-value-</metric>
    <metric>AB-value</metric>
    <metric>satisfaction-overall</metric>
    <metric>polarisation-index</metric>
    <metric>consensus-index</metric>
    <metric>consistency</metric>
    <metric>division-group</metric>
    <enumeratedValueSet variable="Thre_asse">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="Thre_conf">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="policy-timing">
      <value value="15"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="intervention?">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="targeted?">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="intervention-action">
      <value value="&quot;S1-Cognition improvement strategy&quot;"/>
      <value value="&quot;S2-Social identity strategy&quot;"/>
      <value value="&quot;S3-Resistance mitigation strategy&quot;"/>
      <value value="&quot;S4-Support strengthening strategy&quot;"/>
      <value value="&quot;S5-Network reconstruction strategy&quot;"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="experiment (type20) (copy)" repetitions="100" runMetricsEveryStep="true">
    <setup>setup
setup-community</setup>
    <go>go</go>
    <timeLimit steps="200"/>
    <metric>A-supporters</metric>
    <metric>B-supporters</metric>
    <metric>AB-supporters</metric>
    <metric>A-value+</metric>
    <metric>A-value-</metric>
    <metric>A-value</metric>
    <metric>B-value+</metric>
    <metric>B-value-</metric>
    <metric>B-value</metric>
    <metric>AB-value+</metric>
    <metric>AB-value-</metric>
    <metric>AB-value</metric>
    <metric>satisfaction-overall</metric>
    <metric>polarisation-index</metric>
    <metric>consensus-index</metric>
    <metric>consistency</metric>
    <metric>division-group</metric>
    <enumeratedValueSet variable="Thre_asse">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="Thre_conf">
      <value value="0.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="policy-timing">
      <value value="15"/>
      <value value="25"/>
      <value value="35"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="intervention?">
      <value value="0"/>
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="targeted?">
      <value value="0"/>
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="intervention-action">
      <value value="&quot;S1-Cognition improvement strategy&quot;"/>
      <value value="&quot;S2-Social identity strategy&quot;"/>
      <value value="&quot;S3-Resistance mitigation strategy&quot;"/>
      <value value="&quot;S4-Support strengthening strategy&quot;"/>
      <value value="&quot;S5-Network reconstruction strategy&quot;"/>
    </enumeratedValueSet>
  </experiment>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180

inter-groups
0.0
-0.2 0 0.0 1.0
0.0 1 4.0 4.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
