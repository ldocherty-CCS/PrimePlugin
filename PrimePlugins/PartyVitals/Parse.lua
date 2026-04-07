Turbine.Chat.Received = function(sender, args)
    if args.ChatType == Turbine.ChatType.Standard then
        --if not(args.Message) then return end
        -- Handle party change reloading
        if string.find(args.Message, "Fellowship") or string.find(args.Message, "Raid") or string.find(args.Message, "dismiss") or string.find(args.Message, "raid") or string.find(args.Message, "fellowship") or string.find(args.Message, "Group") then
            if string.find( args.Message, " has joined your Fellowship." ) or 
            string.find( args.Message, " has joined your Raid." ) or
            string.find( args.Message, "You have joined a Fellowship." ) or
            string.find( args.Message, "You have joined a Group." ) or
            string.find( args.Message, "You have joined a Raid." ) or
            string.find( args.Message, " has left your Fellowship." ) or
            string.find( args.Message, " has left your Group." ) or
            string.find( args.Message, " has left your Raid." ) or
            string.find( args.Message, "You leave your Fellowship." ) or
            string.find( args.Message, "You leave your Group." ) or
            string.find( args.Message, "You leave your Raid." ) or
            string.find( args.Message, "You dismiss " ) or
            string.find( args.Message, " from the Raid." ) or
            string.find( args.Message, " has been dismissed from your Fellowship." ) or
            string.find( args.Message, " has been dismissed from your Group." ) or
            string.find( args.Message, " has been dismissed from your Raid." ) or
            string.find( args.Message, "You have been dismissed from your Raid." ) or
            string.find( args.Message, "You have been dismissed from your Fellowship." ) or
            string.find( args.Message, "You have been dismissed from your Group." ) or
            string.find( args.Message, "Your Fellowship has been disbanded." ) or
            string.find( args.Message, "Your Raid has been disbanded." ) or
            string.find( args.Message, "You have joined the chat room for your raid, raid chat is now available." ) or
            string.find( args.Message, "You have joined the chat room for your Fellowship, Fellowship chat is now available." ) or
            string.find( args.Message, "the leader of the raid") or
            string.find( args.Message, "the leader of the fellowship") then
                ReloadPlugin()
            end
        end
    end
end